# frozen_string_literal: true

# Re-anchors weave branch threads that lost their ThreadNode (or are about to) onto the
# project Orphans thread or a specified parent strand anchor.
class WeaveThreadOrphanReparent
  class ReparentError < StandardError; end

  class << self
    def unanchored_threads(project)
      inbound = ThreadNode.where(child_thread_id: project.sequences.threads.select(:id)).distinct.pluck(:child_thread_id)
      project.sequences.threads
        .where(is_genesis: false, is_orphans: false)
        .where.not(id: inbound)
        .order(:position, :id)
    end

    def reanchor!(child_thread:, parent_thread:, anchor_sequence:, anchor_bundle: nil)
      new(child_thread.project).reanchor!(
        child_thread: child_thread,
        parent_thread: parent_thread,
        anchor_sequence: anchor_sequence,
        anchor_bundle: anchor_bundle
      )
    end

    def reparent_to_orphans!(child_thread)
      new(child_thread.project).reparent_to_orphans!(child_thread)
    end

    def reparent_anchored_children_to_orphans!(anchor_sequence)
      return if anchor_sequence.blank? || !anchor_sequence.sequence?

      anchor_sequence.thread_nodes_as_anchored_child_threads.includes(:child_thread).find_each do |node|
        reparent_to_orphans!(node.child_thread)
      end
    end

    def reparent_parent_thread_children_to_orphans!(parent_thread)
      return unless parent_thread&.thread?
      return if parent_thread.is_genesis? || parent_thread.is_orphans?

      parent_thread.thread_nodes_as_parent_thread.includes(:child_thread).find_each do |node|
        reparent_to_orphans!(node.child_thread)
      end
    end
  end

  def initialize(project)
    @project = project
  end

  def reanchor!(child_thread:, parent_thread:, anchor_sequence:, anchor_bundle: nil)
    validate_reanchor_targets!(child_thread, parent_thread, anchor_sequence)

    bid = resolve_anchor_bundle_id(parent_thread, anchor_sequence, anchor_bundle)
    attach_or_update_node!(
      child_thread: child_thread,
      parent_thread: parent_thread,
      anchor_sequence_id: anchor_sequence.id,
      anchor_bundle_id: bid
    )
  end

  def reparent_to_orphans!(child_thread)
    raise ReparentError, "Not a branch thread" unless branch_thread?(child_thread)

    orphans = @project.ensure_orphans_thread
    anchor_id = orphans_anchor_sequence_id!(orphans)
    anchor_seq = @project.sequences.generative_sequences.find(anchor_id)

    reanchor!(
      child_thread: child_thread,
      parent_thread: orphans,
      anchor_sequence: anchor_seq,
      anchor_bundle: nil
    )
  end

  def reparent_all_unanchored!
    unanchored = self.class.unanchored_threads(@project)
    unanchored.find_each { |t| reparent_to_orphans!(t) }
    unanchored.count
  end

  private

  def validate_reanchor_targets!(child_thread, parent_thread, anchor_sequence)
    raise ReparentError, "Child must be a branch thread" unless branch_thread?(child_thread)
    raise ReparentError, "Parent must be a thread" unless parent_thread&.thread?
    raise ReparentError, "Cannot attach to genesis or orphans as child" if child_thread.is_genesis? || child_thread.is_orphans?

    unless anchor_sequence.sequence? && anchor_sequence.project_id == @project.id
      raise ReparentError, "Anchor must be a generative sequence in this project"
    end

    flat = parent_thread.flattened_generative_sequence_ids_on_strand
    return if flat.include?(anchor_sequence.id)

    raise ReparentError, "Anchor sequence is not on the parent thread strand"
  end

  def resolve_anchor_bundle_id(parent_thread, anchor_sequence, anchor_bundle)
    if anchor_bundle.present?
      bundle = @project.sequences.bundles.find_by(id: anchor_bundle.id)
      unless bundle && parent_thread.thread_bundle_ids.include?(bundle.id) &&
             bundle.pipeline_generative_sequence_ids.include?(anchor_sequence.id)
        raise ReparentError, "Invalid bundle anchor"
      end

      return bundle.id
    end

    parent_thread.bundle_containing_generative_sequence(anchor_sequence.id)
  end

  def attach_or_update_node!(child_thread:, parent_thread:, anchor_sequence_id:, anchor_bundle_id:)
    sibling_max = ThreadNode
      .where(parent_thread_id: parent_thread.id, parent_generative_sequence_id: anchor_sequence_id)
      .where.not(child_thread_id: child_thread.id)
      .maximum(:child_order)
      .to_i

    node = ThreadNode.find_by(child_thread_id: child_thread.id)
    attrs = {
      parent_thread_id: parent_thread.id,
      parent_generative_sequence_id: anchor_sequence_id,
      parent_bundle_id: anchor_bundle_id,
      child_order: sibling_max + 1
    }

    if node
      unless node.update(attrs)
        raise ReparentError, node.errors.full_messages.to_sentence.presence || "Could not update thread link"
      end
    else
      node = ThreadNode.new(attrs.merge(child_thread_id: child_thread.id))
      unless node.save
        raise ReparentError, node.errors.full_messages.to_sentence.presence || "Could not create thread link"
      end
    end

    node
  end

  def orphans_anchor_sequence_id!(orphans_thread)
    flat = orphans_thread.flattened_generative_sequence_ids_on_strand
    return flat.last if flat.any?

    seq = @project.sequences.create!(
      kind: :sequence,
      title: Sequence::DEFAULT_TITLE,
      intent: Sequence::DEFAULT_INTENT,
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "" }],
      is_term: false,
      created_by: orphans_thread.created_by || @project.user
    )
    pairs = orphans_thread.strand_step_pairs + [[:sequence, seq.id]]
    orphans_thread.update!(
      steps_data: pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
    )
    seq.id
  end

  def branch_thread?(thread)
    thread&.thread? && !thread.is_genesis? && !thread.is_orphans?
  end
end
