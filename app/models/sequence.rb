# frozen_string_literal: true

class Sequence < ApplicationRecord
  DEFAULT_TITLE = "Untitled sequence"
  DEFAULT_INTENT = "Define one clear sentence for the sequence intent."

  BUNDLE_DEFAULT_TITLE = "Untitled bundle"
  BUNDLE_DEFAULT_INTENT = "Describe what this bundle does in one clear sentence."

  THREAD_DEFAULT_TITLE = "Genesis"
  THREAD_DEFAULT_INTENT = "Root strand order for bundles and sequences in this thread."
  SHARE_PUBLIC_NAME_MAX_LENGTH = 255
  ORPHANS_THREAD_TITLE = "Orphans"
  ORPHANS_THREAD_INTENT = "Secondary thread for sequences without a clear place in the Genesis lineage."
  STRAND_FORK_DEFAULT_TITLE = "Untitled strand"
  UNTITLED_THREAD_BRANCH_TITLE = "Untitled thread"

  MoveToThreadDestinationGroups = Struct.new(:parents, :parallels, :children, :cousins, keyword_init: true)
  AttachBranchThreadMenuGroups = Struct.new(:direct_children, :grandchildren, :orphans_children, keyword_init: true)

  belongs_to :project, inverse_of: :sequences
  belongs_to :created_by, class_name: "User", inverse_of: :created_sequences

  has_many :child_dependencies, class_name: "SequenceDependency", foreign_key: :parent_id, dependent: :destroy,
                                inverse_of: :parent
  has_many :parent_dependencies, class_name: "SequenceDependency", foreign_key: :child_id, dependent: :destroy,
                                   inverse_of: :child

  # thread_branch deps store the anchored generative sequence here (not parent_id / child_id).
  has_many :thread_branch_deps_as_anchor, class_name: "SequenceDependency",
                                            foreign_key: :anchor_sequence_id,
                                            dependent: :destroy,
                                            inverse_of: :anchor_sequence

  has_many :thread_nodes_as_parent_thread, class_name: "ThreadNode", foreign_key: :parent_thread_id,
                                            dependent: :destroy, inverse_of: :parent_thread
  has_many :thread_nodes_as_parent_bundle, class_name: "ThreadNode", foreign_key: :parent_bundle_id,
                                            dependent: :destroy, inverse_of: :parent_bundle
  has_many :thread_nodes_as_anchored_child_threads, class_name: "ThreadNode",
                                                      foreign_key: :parent_generative_sequence_id,
                                                      dependent: :destroy, inverse_of: :parent_generative_sequence
  has_one :thread_node_as_child, class_name: "ThreadNode", foreign_key: :child_thread_id, dependent: :destroy,
                                 inverse_of: :child_thread

  has_many :share_inclusions,
           class_name: "SequenceShareInclusion",
           foreign_key: :root_sequence_id,
           dependent: :delete_all,
           inverse_of: :root_sequence
  has_many :included_descendant_threads,
           through: :share_inclusions,
           source: :included_sequence
  has_many :share_inclusions_as_included,
           class_name: "SequenceShareInclusion",
           foreign_key: :included_sequence_id,
           dependent: :delete_all,
           inverse_of: :included_sequence

  has_many :taxonomy_assignments, dependent: :destroy
  has_many :taxonomy_assignment_histories, dependent: :destroy

  enum :kind, { sequence: "sequence", bundle: "bundle", thread: "thread" }, validate: true
  # DB value "none" maps to +unset+ — Active Record reserves .none as a relation scope.
  enum :share_state, { unset: "none", enabled: "enabled", disabled: "disabled" }, validate: true, default: :unset
  enum :share_scope, { everything: "everything", selected: "selected" }, validate: true, default: :everything, prefix: :share_scope

  scope :generative_sequences, -> { where(kind: :sequence) }
  scope :bundles, -> { where(kind: :bundle) }
  scope :threads, -> { where(kind: :thread) }
  scope :genesis_threads, -> { threads.where(is_genesis: true) }
  scope :orphans_threads, -> { threads.where(is_orphans: true) }
  scope :share_defined, -> { threads.where(share_state: %w[enabled disabled]) }
  scope :with_share_enabled, -> { threads.where(share_state: "enabled") }
  scope :terms, -> { generative_sequences.where(is_term: true) }
  scope :non_term_sequences, -> { generative_sequences.where(is_term: false) }
  scope :with_any_taxonomy_term_ids, lambda { |term_ids|
    term_ids = Array(term_ids).map(&:to_i).uniq
    next none if term_ids.empty?

    joins(:taxonomy_assignments).where(taxonomy_assignments: { taxonomy_term_id: term_ids }).distinct
  }

  StepRow = Struct.new(:position, :content, keyword_init: true)
  BundleStepRow = Struct.new(:position, :sequence_id, :sequence_public_id, :title, keyword_init: true)
  ThreadStepRow = Struct.new(:position, :bundle_id, :sequence_id, :title, :bundle_public_id, :sequence_public_id,
                             keyword_init: true) do
    def step_key
      if bundle_id.present?
        "b:#{bundle_public_id}"
      else
        "s:#{sequence_public_id}"
      end
    end
  end

  # Oldest-first thread chain toward Genesis for workspace panel header breadcrumbs (includes Genesis).
  THREAD_WORKSPACE_BREADCRUMB_MAX_VISIBLE = 5

  ThreadWorkspaceBreadcrumb = Struct.new(:full_segments, :ellipsis, keyword_init: true) do
    def visible_segments
      ellipsis ? full_segments.last(Sequence::THREAD_WORKSPACE_BREADCRUMB_MAX_VISIBLE) : full_segments
    end

    def lineage_label_text
      full_segments.filter_map { |s| s&.title.to_s.presence }.join(", ")
    end
  end

  validates :title, :intent, :position, :created_by, presence: true
  validates :public_id, presence: true, uniqueness: true
  validates :position, uniqueness: { scope: [:project_id, :kind] }
  validate :steps_data_must_be_array
  validate :bundle_steps_data_valid, if: -> { bundle? }
  validate :thread_steps_data_valid, if: -> { thread? }
  validate :genesis_flag_valid_for_kind
  validate :orphans_flag_valid_for_kind
  validate :genesis_orphans_mutex
  validate :root_thread_title_immutable, on: :update
  validate :child_thread_must_be_anchored, if: -> { thread? && !new_record? && !is_genesis? && !is_orphans? }
  validates :share_public_name, length: { maximum: SHARE_PUBLIC_NAME_MAX_LENGTH }, allow_nil: true
  validate :share_enabled_requires_thread_and_sharing_allowed, if: -> { share_state_enabled? }

  before_validation :assign_public_id, on: :create
  before_validation :normalize_share_fields_for_kind
  before_validation :default_share_public_name_when_enabling
  before_validation :assign_created_by, on: :create
  before_validation :clear_term_flag_for_non_generative_kinds
  before_validation :trim_trailing_whitespace_from_text_fields
  before_validation :normalize_steps_data
  before_validation :sync_bundle_title_from_first_pipeline, if: :bundle?

  before_destroy :prevent_root_thread_destroy
  # Prepend so we read parent_dependencies / ThreadNodes before has_many(dependent: :destroy) removes rows.
  # Reparent callbacks are registered last so they run first among prepended hooks.
  before_destroy :remove_self_from_bundle_pipeline_steps, prepend: true, if: :sequence?
  before_destroy :remove_self_from_thread_steps, prepend: true, if: -> { bundle? || sequence? }
  before_destroy :nullify_thread_nodes_parent_bundle, prepend: true, if: :bundle?
  before_destroy :reparent_branch_children_before_thread_destroy, prepend: true,
                 if: -> { thread? && !is_genesis? && !is_orphans? }
  before_destroy :reparent_anchored_child_threads_before_destroy, prepend: true,
                 if: -> { sequence? && anchors_child_threads? }

  after_save :sync_sequence_step_dependency_rows, if: :should_sync_sequence_step_rows?
  after_save :sync_thread_step_dependency_rows, if: :should_sync_thread_step_rows?
  after_save :sync_parent_bundle_titles_when_first_sequence_renamed, if: :should_sync_parent_bundle_titles_when_first_sequence_renamed?

  def self.generate_public_id
    loop do
      candidate = SecureRandom.urlsafe_base64(16)
      break candidate unless exists?(public_id: candidate)
    end
  end

  def self.find_by_public_id!(public_id)
    find_by!(public_id: public_id.to_s.strip)
  end

  def to_param
    public_id
  end

  def share_defined?
    share_state_enabled? || share_state_disabled?
  end

  def share_state_enabled?
    share_state == "enabled"
  end

  def share_state_disabled?
    share_state == "disabled"
  end

  def share_state_unset?
    unset? || share_state == "none"
  end

  def share_public_title
    share_public_name.presence || title
  end

  def share_scope_selected?
    share_scope == "selected"
  end

  def share_scope_everything?
    share_scope == "everything"
  end

  def includes_descendant_thread?(thread)
    return false unless thread&.thread?

    return true if share_scope_everything? && share_defined? &&
                   FabricThreadTree.descendant_thread_ids_for(self).include?(thread.id)

    included_descendant_threads.exists?(id: thread.id)
  end

  # Share root: true when the share exposes at least one descendant thread (tease-only does not count).
  def share_has_included_descendant_threads?
    return false unless share_defined?

    if share_scope_everything?
      FabricThreadTree.descendant_thread_ids_for(self).any?
    else
      included_descendant_threads.exists?
    end
  end

  # Whether an anonymous reader may view this thread's content under this share root.
  def share_reader_thread_readable?(thread)
    return false unless thread&.thread? && share_defined?

    thread.id == id || includes_descendant_thread?(thread)
  end

  # Direct child threads for public share bottom navigation (scope + tease aware).
  def share_reader_child_threads_for(parent_thread)
    return [] unless share_defined? && parent_thread&.thread?
    return [] unless share_reader_thread_readable?(parent_thread)

    parent_thread.direct_child_threads_ordered.filter_map do |child|
      readable = share_reader_thread_readable?(child)
      next if !readable && !share_tease?

      { public_id: child.public_id, title: child.title, readable: readable }
    end
  end

  # Ordered direct child threads (public API for share reader and menus).
  def direct_child_threads_ordered
    return [] unless thread?

    ordered_child_threads_for_parent(self)
  end

  def disable_share!
    update!(share_state: :disabled)
  end

  def delete_share!
    transaction do
      share_inclusions.destroy_all
      update!(share_state: :unset, share_public_name: nil, share_scope: :everything, share_tease: false)
    end
  end

  def define_share!(share_public_name: nil, share_scope: :everything, share_tease: false, included_threads: [], enabled: false)
    transaction do
      self.share_public_name = share_public_name.presence || title
      self.share_scope = share_scope
      self.share_tease = share_tease
      self.share_state = enabled && project&.sharing_allowed? ? :enabled : :disabled
      save!
      apply_share_inclusions_for_scope!(included_threads)
    end
  end

  def update_share_config!(share_public_name:, share_scope:, share_tease:, included_threads:, enabled:)
    transaction do
      self.share_public_name = share_public_name.to_s.strip.presence || title
      self.share_scope = share_scope
      self.share_tease = share_tease
      if enabled && project&.sharing_allowed?
        self.share_state = :enabled unless share_state_enabled?
      elsif enabled && !project&.sharing_allowed?
        errors.add(:share_state, "cannot be enabled while project disallows sharing")
        raise ActiveRecord::RecordInvalid, self
      elsif !enabled && share_state_enabled?
        self.share_state = :disabled
      end
      save!
      apply_share_inclusions_for_scope!(included_threads)
    end
  end

  def activate_share!(share_public_name: nil, included_threads: [], share_scope: nil, share_tease: nil)
    transaction do
      self.share_public_name = share_public_name if share_public_name.present?
      self.share_scope = resolved_share_scope_for_activation(share_scope, included_threads)
      self.share_tease = share_tease unless share_tease.nil?
      self.share_state = :enabled
      save!
      apply_share_inclusions_for_scope!(included_threads)
    end
  end

  def replace_share_inclusions!(threads)
    return unless share_defined?

    records = resolve_share_inclusion_threads(threads)
    validate_share_inclusion_parent_chain!(records)
    transaction do
      share_inclusions.destroy_all
      records.each do |included|
        share_inclusions.create!(included_sequence: included)
      end
    end
  end

  def apply_share_inclusions_for_scope!(threads)
    return unless share_defined?

    if share_scope_everything?
      share_inclusions.destroy_all
    else
      replace_share_inclusions!(threads)
    end
  end

  def in_bundle_pipeline?
    return false unless sequence?

    parent_dependencies.sequence_step.exists?
  end

  # Thread whose strand directly references this generative sequence or bundle.
  def strand_host_thread
    parent_dependencies
      .where(kind: [:thread_step_sequence, :thread_step_bundle])
      .includes(:parent)
      .first&.parent
  end

  # Generative sequences referenced by this bundle pipeline, in order (excludes missing ids).
  def pipeline_generative_children_ordered
    ids = pipeline_generative_sequence_ids
    return [] if ids.empty?

    by_id = project.sequences.generative_sequences.where(id: ids).index_by(&:id)
    ids.filter_map { |sid| by_id[sid] }
  end

  def ordered_steps
    if bundle?
      ordered_bundle_steps
    elsif thread?
      ordered_thread_steps
    else
      Array.wrap(steps_data).map.with_index(1) do |raw, i|
        h = raw.is_a?(Hash) ? raw.stringify_keys : {}
        StepRow.new(position: i, content: h.fetch("content", "").to_s)
      end
    end
  end

  # Plain-text export for clipboard copy.
  # Generative sequences: title, intent, numbered steps (default placeholders omitted).
  # Bundles: bundle title, then each non-empty pipeline sequence's copy_as_text.
  def copy_as_text
    return bundle_copy_as_text if bundle?

    lines = []
    append_copy_title_lines!(lines)
    append_copy_intent_lines!(lines)
    append_copy_step_lines!(lines)
    "#{lines.join("\n").strip}\n"
  end

  def bundle_copy_as_text
    parts = [ProjectPdfHtml.to_plain(title.to_s)]
    pipeline_generative_children_ordered.each do |child|
      next if child.empty_for_copy?

      parts << ""
      parts << child.copy_as_text.rstrip
    end
    "#{parts.join("\n").strip}\n"
  end

  def empty_for_copy?
    return false unless sequence?

    default_copy_title? && default_copy_intent? && !copy_steps_present?
  end

  def anchors_child_threads?
    thread_nodes_as_anchored_child_threads.exists?
  end

  def anchored_child_threads_ordered
    thread_nodes_as_anchored_child_threads
      .includes(:child_thread)
      .order(:child_order, :id)
      .filter_map(&:child_thread)
  end

  # Thread workspace panel header: lineage oldest→newest including Genesis when reached (never called for Genesis panel).
  # @return [ThreadWorkspaceBreadcrumb, nil]
  def thread_workspace_breadcrumb_payload
    return nil unless thread?
    return nil if is_genesis?

    ancestors = []
    cursor = self
    seen_parents = {}
    max_hops = 64

    max_hops.times do
      node = ThreadNode.find_by(child_thread_id: cursor.id)
      break unless node

      parent = node.parent_thread
      break unless parent
      break if seen_parents[parent.id]

      seen_parents[parent.id] = true
      ancestors.unshift(parent)
      break if parent.is_genesis?

      cursor = parent
    end

    full_segments = ancestors + [self]
    ellipsis = full_segments.size > THREAD_WORKSPACE_BREADCRUMB_MAX_VISIBLE

    ThreadWorkspaceBreadcrumb.new(full_segments: full_segments, ellipsis: ellipsis)
  end

  def prerequisite_bundle_ids
    child_dependencies.bundle_prerequisite.pluck(:child_id)
  end

  # Replaces prerequisite edges for this bundle. Call inside the same DB transaction as #save when needed.
  def sync_prerequisite_dependencies!(ids)
    return true unless bundle?

    ids = Array(ids).map(&:to_i).uniq - [id]
    valid_ids = project.sequences.bundles.where(id: ids).pluck(:id)
    if ids.size != valid_ids.size
      errors.add(:base, "Invalid prerequisite bundle")
      return false
    end

    child_dependencies.where(kind: :bundle_prerequisite).delete_all

    ids.each do |cid|
      if SequenceDependency.prerequisite_reachable?(cid, id)
        errors.add(:base, "Prerequisite bundles cannot form a cycle")
        return false
      end
    end

    ids.each do |cid|
      SequenceDependency.create!(parent_id: id, child_id: cid, kind: :bundle_prerequisite)
    end
    true
  end

  # Ordered generative sequence IDs in this bundle pipeline (from `steps_data`).
  def pipeline_generative_sequence_ids
    Array.wrap(steps_data).filter_map do |raw|
      next unless raw.is_a?(Hash)

      sid = raw.stringify_keys["sequence_id"]
      sid.present? ? sid.to_i : nil
    end
  end

  # Bundle IDs in strand order (thread steps that reference bundles only).
  def thread_bundle_ids
    strand_step_pairs.filter_map { |k, id| id if k == :bundle }
  end

  # Ordered generative sequence IDs that appear directly on the thread (not inside a bundle).
  def thread_direct_generative_sequence_ids
    strand_step_pairs.filter_map { |k, id| id if k == :sequence }
  end

  # Flattened generative sequence ids along the thread: each bundle expands to its pipeline order.
  def flattened_generative_sequence_ids_on_strand
    return [] unless thread?

    ids = []
    strand_step_pairs.each do |kind, ref_id|
      if kind == :bundle
        b = project.sequences.bundles.find_by(id: ref_id)
        ids.concat(b.pipeline_generative_sequence_ids) if b
      elsif kind == :sequence
        ids << ref_id if ref_id.positive?
      end
    end
    ids
  end

  # Pairs of (:bundle | :sequence, id) in strand order.
  def strand_step_pairs
    return [] unless thread?

    Array.wrap(steps_data).filter_map do |raw|
      next unless raw.is_a?(Hash)

      h = raw.stringify_keys
      if h["bundle_id"].present?
        [:bundle, h["bundle_id"].to_i]
      elsif h["sequence_id"].present?
        [:sequence, h["sequence_id"].to_i]
      end
    end
  end

  # If +sid+ appears inside a bundle on this thread's strand, returns that bundle's id; else nil.
  def bundle_containing_generative_sequence(sid)
    return nil unless thread?

    strand_step_pairs.each do |kind, ref_id|
      next unless kind == :bundle

      b = project.sequences.bundles.find_by(id: ref_id)
      return ref_id if b&.pipeline_generative_sequence_ids&.include?(sid)
    end
    nil
  end

  # Child threads reachable via ThreadNodes anchored on generative sequences in this strand
  # (used by the thread workspace index). Key: generative +sequence id+ on the strand; value: ordered, unique threads.
  def branch_child_threads_by_anchor_generative_sequence_id
    return {} unless thread?

    groups = {}
    seen = Hash.new { |h, k| h[k] = {} }

    thread_nodes_as_parent_thread.includes(:child_thread).order(:child_order, :id).each do |node|
      aid = node.parent_generative_sequence_id
      next if aid.blank?

      ct = node.child_thread
      next unless ct
      next if seen[aid][ct.id]

      seen[aid][ct.id] = true
      (groups[aid] ||= []) << ct
    end
    groups
  end

  # Threads listed under "Move to Thread": other open workspace panels first (order preserved),
  # then branch-linked child threads in strand-walk order. Deduped by thread id.
  def move_to_thread_menu_destinations(open_threads:)
    return [] unless thread?

    seen = {}
    out = []

    Array.wrap(open_threads).each do |t|
      next unless t.is_a?(Sequence) && t.thread?
      next if t.id == id || seen[t.id]

      seen[t.id] = true
      out << t
    end

    bmap = branch_child_threads_by_anchor_generative_sequence_id

    flattened_generative_sequence_ids_on_strand.each do |aid|
      (bmap[aid] || []).each do |ct|
        next if ct.id == id || seen[ct.id]

        seen[ct.id] = true
        out << ct
      end
    end

    strand_anchor_ids = flattened_generative_sequence_ids_on_strand
    orphan_anchors = bmap.keys - strand_anchor_ids
    orphan_anchors.sort.each do |aid|
      (bmap[aid] || []).each do |ct|
        next if ct.id == id || seen[ct.id]

        seen[ct.id] = true
        out << ct
      end
    end

    out
  end

  # Fabric move menu: parent / parallel / child / cousin thread groups for the current thread.
  def move_to_thread_menu_destination_groups
    return MoveToThreadDestinationGroups.new(parents: [], parallels: [], children: [], cousins: []) unless thread?

    parents = ancestor_threads_for_move_menu
    parallels = parallel_threads_for_move_menu
    children = child_threads_for_move_menu
    cousins = cousin_threads_for_move_menu(parallels)
    MoveToThreadDestinationGroups.new(parents: parents, parallels: parallels, children: children, cousins: cousins)
  end

  def move_to_thread_menu_destinations_any?
    g = move_to_thread_menu_destination_groups
    g.parents.any? || g.parallels.any? || g.children.any? || g.cousins.any?
  end

  # Branched threads that can be re-anchored onto +anchor_sequence_id+ (optional +anchor_bundle_id+).
  # +direct_children+ are immediate child threads; +grandchildren+ are their child threads (strand-ordered);
  # +orphans_children+ are direct children of the project Orphans thread.
  def attach_branch_thread_menu_groups(anchor_sequence_id:, anchor_bundle_id: nil)
    empty = AttachBranchThreadMenuGroups.new(direct_children: [], grandchildren: [], orphans_children: [])
    return empty unless thread?

    sid = resolve_generative_sequence_id_for_attach_menu(anchor_sequence_id)
    return empty unless sid

    bid = resolve_bundle_id_for_attach_menu(anchor_bundle_id)

    direct_ids = {}
    direct = attach_branch_threads_attachable_at_anchor(
      direct_child_threads_ordered_for_attach_menu,
      anchor_sequence_id: sid,
      anchor_bundle_id: bid,
      seen: direct_ids
    )

    grandchildren = []
    direct_child_threads_ordered_for_attach_menu.each do |child|
      ordered_child_threads_for_parent(child).each do |t|
        next if direct_ids[t.id]

        attachable = attach_branch_thread_attachable_at_anchor?(
          t,
          anchor_sequence_id: sid,
          anchor_bundle_id: bid
        )
        next unless attachable

        direct_ids[t.id] = true
        grandchildren << t
      end
    end

    orphans_children = attach_branch_orphans_children_attachable_at_anchor(
      anchor_sequence_id: sid,
      anchor_bundle_id: bid,
      seen: direct_ids
    )

    AttachBranchThreadMenuGroups.new(
      direct_children: direct,
      grandchildren: grandchildren,
      orphans_children: orphans_children
    )
  end

  def attach_branch_thread_menu_enabled?(anchor_sequence_id:, anchor_bundle_id: nil)
    g = attach_branch_thread_menu_groups(
      anchor_sequence_id: anchor_sequence_id,
      anchor_bundle_id: anchor_bundle_id
    )
    g.direct_children.any? || g.grandchildren.any? || g.orphans_children.any?
  end

  # Strand has at least one branched descendant (direct, grandchild, or Orphans child) before anchor filtering.
  def attach_branch_thread_menu_relevant?
    return false unless thread?

    direct_child_threads_ordered_for_attach_menu.any? { |t| attach_branch_thread_menu_thread_eligible?(t) } ||
      direct_child_threads_ordered_for_attach_menu.any? do |child|
        ordered_child_threads_for_parent(child).any? { |t| attach_branch_thread_menu_thread_eligible?(t) }
      end ||
      attach_branch_orphans_thread_menu_has_eligible_children?
  end

  private

  def ancestor_threads_for_move_menu
    return [] unless thread?

    ancestors = []
    cursor = self
    seen_parents = {}
    max_hops = 64

    max_hops.times do
      node = cursor.thread_node_as_child
      break unless node

      parent = node.parent_thread
      break unless parent
      break if seen_parents[parent.id]

      seen_parents[parent.id] = true
      ancestors.unshift(parent)
      break if parent.is_genesis?

      cursor = parent
    end

    ancestors
  end

  def parallel_threads_for_move_menu
    return [] unless thread?

    parent = thread_node_as_child&.parent_thread
    return [] unless parent

    ordered_child_threads_for_parent(parent).reject { |t| t.id == id }
  end

  def child_threads_for_move_menu
    return [] unless thread?

    direct_child_threads_ordered_for_attach_menu.reject { |t| t.id == id }
  end

  def cousin_threads_for_move_menu(parallels)
    seen = {}
    out = []
    Array.wrap(parallels).each do |pt|
      ordered_child_threads_for_parent(pt).each do |ct|
        next if ct.id == id || seen[ct.id]

        seen[ct.id] = true
        out << ct
      end
    end
    out
  end

  def ordered_child_threads_for_parent(parent_thread)
    ThreadNode.ordered_thread_nodes_for_parent(parent_thread.id)
      .filter_map(&:child_thread)
      .uniq { |t| t.id }
  end

  def direct_child_threads_ordered_for_attach_menu
    return [] unless thread?

    ordered_child_threads_for_parent(self)
  end

  def resolve_generative_sequence_id_for_attach_menu(raw)
    return nil if raw.blank?

    id = raw.to_i
    if id.positive?
      rec = project.sequences.generative_sequences.find_by(id: id)
      return rec.id if rec
    end

    project.sequences.generative_sequences.find_by(public_id: raw.to_s.strip)&.id
  end

  def resolve_bundle_id_for_attach_menu(raw)
    return nil if raw.blank?

    id = raw.to_i
    if id.positive?
      rec = project.sequences.bundles.find_by(id: id)
      return rec.id if rec
    end

    project.sequences.bundles.find_by(public_id: raw.to_s.strip)&.id
  end

  def attach_branch_threads_attachable_at_anchor(threads, anchor_sequence_id:, anchor_bundle_id:, seen:)
    threads.filter_map do |t|
      next if seen[t.id]
      next unless attach_branch_thread_attachable_at_anchor?(
        t,
        anchor_sequence_id: anchor_sequence_id,
        anchor_bundle_id: anchor_bundle_id
      )

      seen[t.id] = true
      t
    end
  end

  def attach_branch_thread_attachable_at_anchor?(thread, anchor_sequence_id:, anchor_bundle_id:)
    return false unless attach_branch_thread_menu_thread_eligible?(thread)

    node = thread.thread_node_as_child
    return false unless node

    !(node.parent_thread_id == id &&
      node.parent_generative_sequence_id == anchor_sequence_id &&
      (node.parent_bundle_id || 0) == (anchor_bundle_id || 0))
  end

  def attach_branch_thread_menu_thread_eligible?(thread)
    thread.thread? && !thread.is_genesis? && !thread.is_orphans? && thread.thread_node_as_child.present?
  end

  def attach_branch_orphans_thread_menu_has_eligible_children?
    orphans = project.orphans_thread
    return false unless orphans

    ordered_child_threads_for_parent(orphans).any? { |t| attach_branch_thread_menu_thread_eligible?(t) }
  end

  def attach_branch_orphans_children_attachable_at_anchor(anchor_sequence_id:, anchor_bundle_id:, seen:)
    orphans = project.orphans_thread
    return [] unless orphans

    attach_branch_threads_attachable_at_anchor(
      ordered_child_threads_for_parent(orphans),
      anchor_sequence_id: anchor_sequence_id,
      anchor_bundle_id: anchor_bundle_id,
      seen: seen
    )
  end

  def plain_copy_field(value)
    ProjectPdfHtml.to_plain(value.to_s).strip
  end

  def default_copy_title?
    plain = plain_copy_field(title)
    plain.blank? || plain == DEFAULT_TITLE
  end

  def default_copy_intent?
    plain = plain_copy_field(intent)
    plain.blank? || plain == DEFAULT_INTENT
  end

  def copy_steps_present?
    ordered_steps.any? { |step| plain_copy_field(step.content).present? }
  end

  def append_copy_title_lines!(lines)
    plain = plain_copy_field(title)
    return if plain.blank? || plain == DEFAULT_TITLE

    lines << plain
    lines << ""
  end

  def append_copy_intent_lines!(lines)
    plain = plain_copy_field(intent)
    return if plain.blank? || plain == DEFAULT_INTENT

    lines << plain
    lines << ""
  end

  def append_copy_step_lines!(lines)
    ordered_steps.each_with_index do |step, i|
      plain = plain_copy_field(step.content)
      lines << "#{i + 1}. #{plain}" if plain.present?
    end
  end

  def assign_created_by
    self.created_by ||= Current.user || project&.user
  end

  def trim_trailing_whitespace_from_text_fields
    self.title = TextInputSanitizer.trim_trailing(title)
    self.intent = TextInputSanitizer.trim_trailing(intent)
  end

  def sync_bundle_title_from_first_pipeline
    ids = pipeline_generative_sequence_ids
    if ids.empty?
      self.title = BUNDLE_DEFAULT_TITLE
      return
    end

    # Keep bundle title in lockstep with the first pipeline sequence only when the pipeline
    # membership or order changes. Title-only edits (e.g. thread editor autosave) should persist.
    return unless will_save_change_to_steps_data?

    first = project.sequences.generative_sequences.find_by(id: ids.first)
    self.title = first&.title.to_s.presence || BUNDLE_DEFAULT_TITLE
  end

  def genesis_flag_valid_for_kind
    return unless is_genesis && !thread?

    errors.add(:is_genesis, "may only be set on threads")
  end

  def orphans_flag_valid_for_kind
    return unless is_orphans && !thread?

    errors.add(:is_orphans, "may only be set on threads")
  end

  def genesis_orphans_mutex
    return unless is_genesis && is_orphans

    errors.add(:base, "cannot be both genesis and orphans thread")
  end

  def root_thread_title_immutable
    return unless thread? && (is_genesis? || is_orphans?)
    return unless will_save_change_to_title?

    errors.add(:title, "cannot be changed for this thread")
  end

  def prevent_root_thread_destroy
    return unless thread? && (is_genesis? || is_orphans?)
    return if Thread.current[:wiping_project_id_for_sequences].to_i == project_id.to_i

    errors.add(:base, "Cannot destroy root thread")
    throw :abort
  end

  def reparent_anchored_child_threads_before_destroy
    WeaveThreadOrphanReparent.reparent_anchored_children_to_orphans!(self)
  rescue WeaveThreadOrphanReparent::ReparentError => e
    errors.add(:base, "Cannot delete sequence: #{e.message}")
    throw :abort
  end

  def reparent_branch_children_before_thread_destroy
    return if Thread.current[:wiping_project_id_for_sequences].to_i == project_id.to_i
    return unless thread_nodes_as_parent_thread.exists?

    WeaveThreadOrphanReparent.reparent_parent_thread_children_to_orphans!(self)
  rescue WeaveThreadOrphanReparent::ReparentError => e
    errors.add(:base, "Cannot delete thread: #{e.message}")
    throw :abort
  end

  def nullify_thread_nodes_parent_bundle
    ThreadNode.where(parent_bundle_id: id).update_all(parent_bundle_id: nil)
  end

  def child_thread_must_be_anchored
    return if is_genesis? || is_orphans?
    return unless thread?

    return if thread_node_as_child.present?
    return if parent_dependencies.where(kind: :thread_branch).exists?

    errors.add(:base, "non-root threads must be anchored to a parent thread strand")
  end

  def clear_term_flag_for_non_generative_kinds
    self.is_term = false if bundle? || thread?
  end

  def normalize_steps_data
    if bundle?
      normalize_steps_data_bundle
    elsif thread?
      normalize_steps_data_thread
    else
      normalize_steps_data_sequence
    end
  end

  def normalize_steps_data_sequence
    self.steps_data = Array.wrap(steps_data).filter_map do |raw|
      next unless raw.is_a?(Hash)

      c = raw.stringify_keys.fetch("content", "").to_s.strip
      { "content" => c }
    end
  end

  def normalize_steps_data_bundle
    seen = {}
    self.steps_data = Array.wrap(steps_data).filter_map do |raw|
      next unless raw.is_a?(Hash)

      sid = raw.stringify_keys["sequence_id"]
      next if sid.blank?

      id_val = sid.to_i
      next if id_val <= 0
      next if seen[id_val]

      seen[id_val] = true
      { "sequence_id" => id_val }
    end
  end

  # Interleaved bundle_id and sequence_id steps; at most one key per row.
  def normalize_steps_data_thread
    seen_bundle = {}
    seen_seq = {}
    self.steps_data = Array.wrap(steps_data).filter_map do |raw|
      next unless raw.is_a?(Hash)

      h = raw.stringify_keys
      if h["bundle_id"].present?
        id_val = h["bundle_id"].to_i
        next if id_val <= 0
        next if seen_bundle[id_val]

        seen_bundle[id_val] = true
        { "bundle_id" => id_val }
      elsif h["sequence_id"].present?
        id_val = h["sequence_id"].to_i
        next if id_val <= 0
        next if seen_seq[id_val]

        seen_seq[id_val] = true
        { "sequence_id" => id_val }
      end
    end
  end

  def ordered_bundle_steps
    ids = pipeline_generative_sequence_ids
    titles_by_id = project.sequences.generative_sequences.where(id: ids).index_by(&:id)
    ids.each_with_index.map do |sid, i|
      row = titles_by_id[sid]
      BundleStepRow.new(
        position: i + 1,
        sequence_id: sid,
        sequence_public_id: row&.public_id,
        title: row&.title.to_s
      )
    end
  end

  def ordered_thread_steps
    bundle_ids = strand_step_pairs.filter_map { |kind, ref_id| ref_id if kind == :bundle }
    sequence_ids = strand_step_pairs.filter_map { |kind, ref_id| ref_id if kind == :sequence }
    bundles_by_id = project.sequences.bundles.where(id: bundle_ids).index_by(&:id)
    sequences_by_id = project.sequences.generative_sequences.where(id: sequence_ids).index_by(&:id)

    strand_step_pairs.each_with_index.map do |(kind, ref_id), i|
      if kind == :bundle
        bundle = bundles_by_id[ref_id]
        ThreadStepRow.new(
          position: i + 1,
          bundle_id: ref_id,
          sequence_id: nil,
          title: bundle&.title.to_s,
          bundle_public_id: bundle&.public_id,
          sequence_public_id: nil
        )
      else
        sequence = sequences_by_id[ref_id]
        ThreadStepRow.new(
          position: i + 1,
          bundle_id: nil,
          sequence_id: ref_id,
          title: sequence&.title.to_s,
          bundle_public_id: nil,
          sequence_public_id: sequence&.public_id
        )
      end
    end
  end

  def bundle_steps_data_valid
    ids = pipeline_generative_sequence_ids
    return if ids.empty?

    valid = project.sequences.generative_sequences.where(id: ids).pluck(:id)
    invalid = ids - valid
    return if invalid.empty?

    errors.add(:steps_data, "references unknown or non-generative sequences")
  end

  def thread_steps_data_valid
    strand_step_pairs.each do |kind, ref_id|
      case kind
      when :bundle
        unless project.sequences.bundles.where(id: ref_id).exists?
          errors.add(:steps_data, "references unknown bundle")
          return
        end
      when :sequence
        unless project.sequences.generative_sequences.where(id: ref_id).exists?
          errors.add(:steps_data, "references unknown or non-generative sequence")
          return
        end
      end
    end
  end

  def remove_self_from_bundle_pipeline_steps
    parent_dependencies.sequence_step.includes(:parent).find_each do |dep|
      parent = dep.parent
      next unless parent&.bundle?

      filtered = Array.wrap(parent.steps_data).reject do |h|
        h.is_a?(Hash) && h.stringify_keys["sequence_id"].to_i == id
      end
      parent.update!(steps_data: filtered)
    end
  end

  def remove_self_from_thread_steps
    kinds = [SequenceDependency.kinds[:thread_step_bundle], SequenceDependency.kinds[:thread_step_sequence]]
    parent_dependencies.where(kind: kinds).includes(:parent).find_each do |dep|
      parent = dep.parent
      next unless parent&.thread?

      filtered = Array.wrap(parent.steps_data).reject do |h|
        next false unless h.is_a?(Hash)

        sh = h.stringify_keys
        if bundle?
          sh["bundle_id"].to_i == id
        elsif sequence?
          sh["sequence_id"].to_i == id
        else
          false
        end
      end
      parent.update!(steps_data: filtered)
    end
  end

  def should_sync_sequence_step_rows?
    bundle? && saved_change_to_steps_data?
  end

  def should_sync_parent_bundle_titles_when_first_sequence_renamed?
    sequence? && saved_change_to_title?
  end

  def sync_parent_bundle_titles_when_first_sequence_renamed
    parent_dependencies.where(kind: :sequence_step).includes(:parent).find_each do |dep|
      parent = dep.parent
      next unless parent&.bundle?

      ids = parent.pipeline_generative_sequence_ids
      next if ids.empty? || ids.first != id

      new_title = title.to_s
      parent.update_column(:title, new_title) if parent.title != new_title
    end
  end

  def sync_sequence_step_dependency_rows
    SequenceDependency.where(parent_id: id, kind: :sequence_step).delete_all

    pipeline_generative_sequence_ids.each_with_index do |child_id, index|
      SequenceDependency.create!(
        parent_id: id,
        child_id: child_id,
        kind: :sequence_step,
        position: index + 1
      )
    end
  end

  def should_sync_thread_step_rows?
    thread? && saved_change_to_steps_data?
  end

  def sync_thread_step_dependency_rows
    SequenceDependency.where(parent_id: id).where(kind: [:thread_step_bundle, :thread_step_sequence]).delete_all

    strand_step_pairs.each_with_index do |(kind, child_id), index|
      dep_kind = (kind == :bundle) ? :thread_step_bundle : :thread_step_sequence
      SequenceDependency.create!(
        parent_id: id,
        child_id: child_id,
        kind: dep_kind,
        position: index + 1
      )
    end
  end

  def steps_data_must_be_array
    errors.add(:steps_data, "must be an array") unless steps_data.nil? || steps_data.is_a?(Array)
  end

  def assign_public_id
    self.public_id = self.class.generate_public_id if public_id.blank?
  end

  def normalize_share_fields_for_kind
    return if thread?

    if share_state_enabled? || share_state_disabled?
      errors.add(:share_state, "may only be set on threads")
    end

    self.share_state = :unset
    self.share_public_name = nil
    self.share_scope = :everything
    self.share_tease = false
  end

  def default_share_public_name_when_enabling
    return unless thread? && share_state_enabled? && share_public_name.blank?

    self.share_public_name = title
  end

  def share_enabled_requires_thread_and_sharing_allowed
    unless thread?
      errors.add(:share_state, "may only be enabled on threads")
      return
    end

    return if project&.sharing_allowed?

    errors.add(:share_state, "cannot be enabled while project disallows sharing")
  end

  def resolve_share_inclusion_threads(threads)
    Array(threads).filter_map do |entry|
      case entry
      when Sequence
        entry
      else
        project.sequences.threads.find_by(id: entry)
      end
    end.uniq
  end

  def validate_share_inclusion_parent_chain!(records)
    included_ids = records.map(&:id).to_set
    records.each do |included|
      path = FabricThreadTree.thread_path_from_root(self, included)
      path.each do |thread_id|
        next if thread_id == id

        unless included_ids.include?(thread_id)
          errors.add(:base, "included threads must include every ancestor on the path from the share root")
          raise ActiveRecord::RecordInvalid, self
        end
      end
    end
  end

  def resolved_share_scope_for_activation(explicit_scope, included_threads)
    return explicit_scope if explicit_scope.present?

    included_threads.any? ? :selected : :everything
  end
end
