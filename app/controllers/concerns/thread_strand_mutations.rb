# frozen_string_literal: true

# Member actions on `Sequence` when kind is `thread`: reorder strand steps, insert bundle/sequence, fork child strand.
module ThreadStrandMutations
  extend ActiveSupport::Concern
  include SequencePublicIdLookup

  def thread_update_steps
    pairs = parse_strand_step_pairs_from_public_id_param
    current = @sequence.strand_step_pairs

    unless reorder_pairs_valid?(current, pairs)
      if workspace_autosave_request?
        head :unprocessable_entity
      else
        redirect_to thread_redirect_url, alert: "Invalid strand order."
      end
      return
    end

    @sequence.steps_data = pairs.map do |kind, sid|
      kind == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid }
    end
    if @sequence.save
      if workspace_autosave_request?
        head :no_content
      else
        redirect_to thread_redirect_url, notice: "Strand order updated."
      end
    elsif workspace_autosave_request?
      render json: { errors: @sequence.errors.full_messages }, status: :unprocessable_entity
    else
      redirect_to thread_redirect_url, alert: @sequence.errors.full_messages.to_sentence.presence || "Could not update order."
    end
  end

  def thread_insert_bundle
    insert = params[:insert].to_s
    anchor_id = resolve_bundle_id_from_param(params[:relative_to_bundle_id])
    new_bundle = nil

    ActiveRecord::Base.transaction do
      position = @project.sequences.bundles.maximum(:position).to_i + 1
      new_bundle = @project.sequences.create!(
        kind: :bundle,
        title: Sequence::BUNDLE_DEFAULT_TITLE,
        intent: Sequence::BUNDLE_DEFAULT_INTENT,
        position: position,
        steps_data: [],
        is_term: false
      )

      pairs = @sequence.strand_step_pairs.dup

      case insert
      when "end"
        pairs << [:bundle, new_bundle.id]
      when "before"
        idx = pairs.index([:bundle, anchor_id])
        raise ActiveRecord::Rollback unless idx

        pairs.insert(idx, [:bundle, new_bundle.id])
      when "after"
        idx = pairs.index([:bundle, anchor_id])
        raise ActiveRecord::Rollback unless idx

        pairs.insert(idx + 1, [:bundle, new_bundle.id])
      else
        raise ActiveRecord::Rollback
      end

      @sequence.steps_data = pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
      raise ActiveRecord::Rollback unless @sequence.save
    end

    if new_bundle&.persisted?
      redirect_to thread_redirect_url(focus_bundle_id: new_bundle.public_id), notice: "Bundle added."
    else
      redirect_to thread_redirect_url,
                  alert: new_bundle&.errors&.full_messages&.to_sentence.presence || "Could not add bundle."
    end
  end

  def thread_insert_sequence
    insert = params[:insert].to_s
    strand_was_empty = @sequence.strand_step_pairs.empty?
    new_seq = nil

    ActiveRecord::Base.transaction do
      scope = @project.sequences.generative_sequences
      position = scope.maximum(:position).to_i + 1
      new_seq = @project.sequences.create!(
        kind: :sequence,
        title: Sequence::DEFAULT_TITLE,
        intent: Sequence::DEFAULT_INTENT,
        position: position,
        steps_data: [{ "content" => "" }],
        is_term: false
      )

      pairs = @sequence.strand_step_pairs.dup

      case insert
      when "end"
        pairs << [:sequence, new_seq.id]
      when "before", "after"
        kind = params[:relative_kind].to_s == "bundle" ? :bundle : :sequence
        anchor_id =
          if kind == :bundle
            resolve_bundle_id_from_param(params[:relative_to_id])
          else
            resolve_generative_sequence_id_from_param(params[:relative_to_id])
          end
        token = [kind, anchor_id]
        idx = pairs.index(token)
        raise ActiveRecord::Rollback unless idx

        if insert == "before"
          pairs.insert(idx, [:sequence, new_seq.id])
        else
          pairs.insert(idx + 1, [:sequence, new_seq.id])
        end
      else
        raise ActiveRecord::Rollback
      end

      @sequence.steps_data = pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
      raise ActiveRecord::Rollback unless @sequence.save
    end

    if new_seq&.persisted?
      if workspace_autosave_request?
        render json: thread_insert_sequence_autosave_json(new_seq, strand_was_empty: strand_was_empty), status: :created
      else
        redirect_to thread_redirect_url(focus_transformation_id: new_seq.public_id), notice: "Sequence added."
      end
    elsif workspace_autosave_request?
      render json: {
        error: thread_insert_sequence_error_message(new_seq)
      }, status: :unprocessable_entity
    else
      redirect_to thread_redirect_url,
                  alert: thread_insert_sequence_error_message(new_seq)
    end
  end

  def thread_duplicate_strand_child_sequence
    source_id = resolve_generative_sequence_id_from_param(params[:source_sequence_id])
    pairs = @sequence.strand_step_pairs
    idx = pairs.index([:sequence, source_id])
    unless idx
      redirect_to thread_redirect_url, alert: "Sequence is not on this strand."
      return
    end

    src = @project.sequences.generative_sequences.find_by(id: source_id)
    unless src
      redirect_to thread_redirect_url, alert: "Sequence not found."
      return
    end

    copy = nil
    ActiveRecord::Base.transaction do
      position = @project.sequences.generative_sequences.maximum(:position).to_i + 1
      copy = @project.sequences.create!(
        kind: :sequence,
        is_term: src.is_term,
        title: duplicate_sequence_title(src.title),
        intent: src.intent.to_s,
        position: position,
        steps_data: duplicate_steps_data(src.steps_data)
      )
      raise ActiveRecord::Rollback unless copy.persisted?

      new_pairs = pairs.dup
      new_pairs.insert(idx + 1, [:sequence, copy.id])
      @sequence.steps_data =
        new_pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
      raise ActiveRecord::Rollback unless @sequence.save
    end

    if copy&.persisted?
      redirect_to thread_redirect_url(focus_transformation_id: copy.public_id), notice: "Sequence duplicated."
    else
      redirect_to thread_redirect_url,
                  alert: copy&.errors&.full_messages&.to_sentence.presence || "Could not duplicate sequence."
    end
  end

  def thread_paste_sequence
    strand_was_empty = @sequence.strand_step_pairs.empty?
    parsed = SequenceClipboardPayload.parse_payload_param(params[:payload])
    result = SequenceClipboard::PasteSequence.new(
      project: @project,
      thread: @sequence,
      payload: parsed[:payload],
      insert: params[:insert],
      relative_kind: params[:relative_kind],
      relative_to_id: params[:relative_to_id],
      target_sequence_id: params[:target_sequence_id],
      confirmed: params[:confirmed]
    ).call

    respond_to_paste_sequence_result(result, strand_was_empty: strand_was_empty)
  rescue SequenceClipboardPayload::ParseError => e
    respond_to_paste_failure(e.message)
  rescue SequenceClipboard::ConfirmationRequired
    render json: { confirmation_required: true }, status: :unprocessable_entity
  rescue ActiveRecord::RecordInvalid => e
    respond_to_paste_failure(e.record.errors.full_messages.to_sentence.presence || "Could not paste sequence.")
  end

  def thread_paste_bundle
    strand_was_empty = @sequence.strand_step_pairs.empty?
    parsed = SequenceClipboardPayload.parse_payload_param(params[:payload])
    result = SequenceClipboard::PasteBundle.new(
      project: @project,
      thread: @sequence,
      payload: parsed[:payload],
      insert: params[:insert],
      relative_kind: params[:relative_kind],
      relative_to_id: params[:relative_to_id]
    ).call

    respond_to_paste_bundle_result(result, strand_was_empty: strand_was_empty)
  rescue SequenceClipboardPayload::ParseError => e
    respond_to_paste_failure(e.message)
  rescue ActiveRecord::RecordInvalid => e
    respond_to_paste_failure(e.record.errors.full_messages.to_sentence.presence || "Could not paste bundle.")
  end

  def thread_fork_strand
    thread_title = TextInputSanitizer.trim_trailing(params[:thread_title])
    if thread_title.blank?
      redirect_to thread_redirect_url, alert: "Thread name is required."
      return
    end

    anchor_seq_id = resolve_generative_sequence_id_from_param(params[:parent_generative_sequence_id])
    flat = @sequence.flattened_generative_sequence_ids_on_strand
    unless anchor_seq_id && flat.include?(anchor_seq_id)
      redirect_to thread_redirect_url, alert: "Sequence is not on this strand."
      return
    end

    parent_bundle_id = @sequence.bundle_containing_generative_sequence(anchor_seq_id)

    child_thread = nil
    new_seq = nil
    ActiveRecord::Base.transaction do
      threads_scope = @project.sequences.threads
      position = threads_scope.maximum(:position).to_i + 1
      child_thread = @project.sequences.create!(
        kind: :thread,
        title: thread_title,
        intent: Sequence::THREAD_DEFAULT_INTENT,
        position: position,
        steps_data: [],
        is_genesis: false,
        is_orphans: false,
        is_term: false
      )

      sibling_max = ThreadNode.where(parent_thread_id: @sequence.id, parent_generative_sequence_id: anchor_seq_id)
        .maximum(:child_order).to_i

      ThreadNode.create!(
        parent_thread_id: @sequence.id,
        parent_bundle_id: parent_bundle_id,
        parent_generative_sequence_id: anchor_seq_id,
        child_thread_id: child_thread.id,
        child_order: sibling_max + 1
      )

      seq_position = @project.sequences.generative_sequences.maximum(:position).to_i + 1
      new_seq = @project.sequences.create!(
        kind: :sequence,
        title: Sequence::DEFAULT_TITLE,
        intent: Sequence::DEFAULT_INTENT,
        position: seq_position,
        steps_data: [{ "content" => "" }],
        is_term: false
      )
      raise ActiveRecord::Rollback unless new_seq.persisted?

      child_thread.steps_data = [{ "sequence_id" => new_seq.id }]
      raise ActiveRecord::Rollback unless child_thread.save
    end

    if child_thread&.persisted? && new_seq&.persisted?
      redirect_to thread_redirect_url(
        open_threads: fork_open_threads_param(@sequence.id, child_thread.id),
        weave_thread: child_thread.public_id,
        focus_transformation_id: new_seq.public_id,
        thread_partner: nil
      ),
                  notice: "New strand created."
    else
      redirect_to thread_redirect_url,
                  alert: child_thread&.errors&.full_messages&.to_sentence.presence ||
                    new_seq&.errors&.full_messages&.to_sentence.presence ||
                    "Could not create strand."
    end
  end

  def thread_unbundle_pipeline_sequence
    bundle_id = resolve_bundle_id_from_param(params[:bundle_id])
    sequence_id = resolve_generative_sequence_id_from_param(params[:sequence_id])
    if bundle_id.blank? || sequence_id.blank?
      respond_unbundle_failure("Invalid request.")
      return
    end

    bundle = @project.sequences.bundles.find_by(id: bundle_id)
    gen = @project.sequences.generative_sequences.find_by(id: sequence_id)
    unless bundle && gen
      respond_unbundle_failure("Bundle or sequence not found.")
      return
    end

    thread = @sequence
    pairs = thread.strand_step_pairs
    b_idx = pairs.index([:bundle, bundle.id])
    unless b_idx
      respond_unbundle_failure("Bundle is not on this strand.")
      return
    end

    pipeline_ids = bundle.pipeline_generative_sequence_ids
    unless pipeline_ids.include?(gen.id)
      respond_unbundle_failure("Sequence is not in this bundle.")
      return
    end

    first_in_bundle = pipeline_ids.first == gen.id
    remaining_ids = pipeline_ids.reject { |sid| sid == gen.id }

    new_bundle_steps = Array.wrap(bundle.steps_data).reject do |raw|
      raw.is_a?(Hash) && raw.stringify_keys["sequence_id"].to_i == gen.id
    end

    pairs_work = pairs.dup
    if first_in_bundle
      pairs_work.insert(b_idx, [:sequence, gen.id])
    else
      pairs_work.insert(b_idx + 1, [:sequence, gen.id])
    end

    bundle_idx = pairs_work.index([:bundle, bundle.id])
    unless bundle_idx
      respond_unbundle_failure("Could not update strand.")
      return
    end

    if remaining_ids.empty?
      pairs_work.delete_at(bundle_idx)
    elsif remaining_ids.size == 1
      pairs_work[bundle_idx] = [:sequence, remaining_ids.first]
    end

    unless strand_pairs_referential_integrity?(pairs_work)
      respond_unbundle_failure("Would create a duplicate entry on the strand.")
      return
    end

    ok = false
    err_msg = nil
    ActiveRecord::Base.transaction do
      if remaining_ids.size >= 2
        bundle.steps_data = new_bundle_steps
        unless bundle.save
          err_msg = bundle.errors.full_messages.to_sentence.presence || "Could not update bundle."
          raise ActiveRecord::Rollback
        end
      end

      thread.steps_data =
        pairs_work.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
      unless thread.save
        err_msg = thread.errors.full_messages.to_sentence.presence || "Could not update strand."
        raise ActiveRecord::Rollback
      end

      if remaining_ids.size < 2
        unless bundle.destroy
          err_msg = bundle.errors.full_messages.to_sentence.presence || "Could not remove bundle."
          raise ActiveRecord::Rollback
        end
      end

      ok = true
    end

    if ok
      bundle_destroyed = remaining_ids.size < 2
      bundle_public_id = bundle.public_id
      extras = { focus_transformation_id: gen.public_id }
      extras[:focus_bundle_id] = bundle.public_id unless bundle_destroyed
      if workspace_autosave_request?
        head :no_content
      else
        redirect_to unbundle_success_redirect_url(
          bundle_id,
          extras,
          bundle_destroyed: bundle_destroyed,
          bundle_public_id: bundle_public_id
        ),
                    notice: "Sequence removed from bundle."
      end
    else
      respond_unbundle_failure(err_msg || "Could not unbundle.")
    end
  end

  def thread_dissolve_strand_bundle
    bundle_id = resolve_bundle_id_from_param(params[:bundle_id])
    if bundle_id.blank?
      respond_unbundle_failure("Invalid request.")
      return
    end

    bundle = @project.sequences.bundles.find_by(id: bundle_id)
    thread = @sequence
    pairs = thread.strand_step_pairs
    b_idx = pairs.index([:bundle, bundle_id])

    unless bundle && b_idx
      respond_unbundle_failure("Bundle is not on this strand.")
      return
    end

    pipeline_ids = bundle.pipeline_generative_sequence_ids
    replacement = pipeline_ids.map { |sid| [:sequence, sid] }
    new_pairs = pairs[0...b_idx] + replacement + (pairs[(b_idx + 1)..] || [])

    unless strand_pairs_referential_integrity?(new_pairs)
      respond_unbundle_failure("Would create a duplicate entry on the strand.")
      return
    end

    ok = false
    err_msg = nil
    ActiveRecord::Base.transaction do
      thread.steps_data =
        new_pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
      unless thread.save
        err_msg = thread.errors.full_messages.to_sentence.presence || "Could not update strand."
        raise ActiveRecord::Rollback
      end

      unless bundle.destroy
        err_msg = bundle.errors.full_messages.to_sentence.presence || "Could not remove bundle."
        raise ActiveRecord::Rollback
      end

      ok = true
    end

    if ok
      extras = {}
      extras[:focus_transformation_id] = @project.sequences.generative_sequences.find_by(id: pipeline_ids.first)&.public_id if pipeline_ids.any?
      extras[:focus_bundle_id] = nil
      if workspace_autosave_request?
        head :no_content
      else
        redirect_to unbundle_success_redirect_url(
          bundle_id,
          extras,
          bundle_destroyed: true,
          bundle_public_id: bundle.public_id
        ),
                    notice: "Bundle unbundled onto strand."
      end
    else
      respond_unbundle_failure(err_msg || "Could not unbundle.")
    end
  end

  def thread_merge_adjacent_strand_steps
    token_pair = parse_strand_step_token_from_public_id_param
    unless token_pair
      respond_merge_failure("Invalid strand step.")
      return
    end

    direction = params[:merge_direction].to_s
    unless %w[previous next].include?(direction)
      respond_merge_failure("Invalid merge direction.")
      return
    end

    pairs = @sequence.strand_step_pairs
    if pairs.size < 2
      respond_merge_failure("Nothing to merge with.")
      return
    end

    focus_idx = pairs.index(token_pair)
    unless focus_idx
      respond_merge_failure("Step is not on this strand.")
      return
    end

    left_idx, left, right =
      if direction == "previous"
        if focus_idx.zero?
          respond_merge_failure("Nothing above to bundle with.")
          return
        end
        [focus_idx - 1, pairs[focus_idx - 1], pairs[focus_idx]]
      else
        if focus_idx >= pairs.size - 1
          respond_merge_failure("Nothing below to bundle with.")
          return
        end
        [focus_idx, pairs[focus_idx], pairs[focus_idx + 1]]
      end

    err_msg = nil
    surviving_bundle_id = nil
    ActiveRecord::Base.transaction do
      surviving_bundle_id, err_msg = apply_adjacent_strand_merge!(@project, @sequence, pairs, left_idx, left, right)
      raise ActiveRecord::Rollback if err_msg.present? || surviving_bundle_id.nil?
    end

    if surviving_bundle_id
      if workspace_autosave_request?
        head :no_content
      else
        surviving_bundle = @project.sequences.bundles.find_by(id: surviving_bundle_id)
        redirect_to thread_redirect_url(focus_bundle_id: surviving_bundle.public_id), notice: "Bundled."
      end
    else
      respond_merge_failure(err_msg || "Could not bundle.")
    end
  end

  def thread_move_sequence_to_thread
    source_thread = @sequence
    gen_id = resolve_generative_sequence_id_from_param(params[:sequence_id])
    target_tid = resolve_thread_id_from_param(params[:target_thread_id])
    from_bundle_id = resolve_bundle_id_from_param(params[:from_bundle_id])

    if gen_id.blank? || target_tid.blank?
      respond_move_sequence_failure("Invalid request.")
      return
    end

    target_thread = @project.sequences.threads.find_by(id: target_tid)
    unless target_thread && target_thread.id != source_thread.id
      respond_move_sequence_failure("Invalid target thread.")
      return
    end

    if ThreadNode.exists?(
      parent_thread_id: source_thread.id,
      parent_generative_sequence_id: gen_id,
      child_thread_id: target_thread.id
    )
      respond_move_sequence_failure("Cannot move a sequence into a thread branched from that sequence.")
      return
    end

    gen = @project.sequences.generative_sequences.find_by(id: gen_id)
    unless gen
      respond_move_sequence_failure("Sequence not found.")
      return
    end

    dest_tid = target_tid
    err_msg = nil
    ActiveRecord::Base.transaction do
      if from_bundle_id.present?
        err_msg = apply_move_sequence_off_bundle!(source_thread, from_bundle_id, gen)
      else
        err_msg = apply_move_sequence_off_strand_step!(source_thread, gen_id)
      end

      if err_msg.present?
        raise ActiveRecord::Rollback
      end

      if target_thread.flattened_generative_sequence_ids_on_strand.include?(gen_id)
        err_msg = "Sequence is already on the target strand."
        raise ActiveRecord::Rollback
      end

      new_target_pairs = target_thread.strand_step_pairs + [[:sequence, gen_id]]
      unless strand_pairs_referential_integrity?(new_target_pairs)
        err_msg = "Cannot add sequence to the target strand."
        raise ActiveRecord::Rollback
      end

      target_thread.steps_data =
        new_target_pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
      unless target_thread.save
        err_msg = target_thread.errors.full_messages.to_sentence.presence || "Could not update target strand."
        raise ActiveRecord::Rollback
      end

      err_msg = migrate_thread_nodes_for_anchor!(
        source_thread: source_thread,
        target_thread: target_thread,
        anchor_sequence_id: gen_id,
        anchor_bundle_id: nil
      )
      if err_msg.present?
        raise ActiveRecord::Rollback
      end
    end

    if err_msg.blank?
      dest_thread = target_thread
      gen = @project.sequences.generative_sequences.find(gen_id)
      merged_opts =
        workspace_editor_redirect_options.stringify_keys.merge(
          "weave_thread" => dest_thread.public_id,
          "focus_transformation_id" => gen.public_id,
          "open_threads" => move_sequence_redirect_open_threads(dest_thread.public_id),
          "focus_bundle_id" => ""
        )
      ref = params[:redirect_to].to_s
      next_url =
        if ref.start_with?("/") && !ref.include?("..")
          merge_query_for_url("#{request.protocol}#{request.host_with_port}#{ref}", merged_opts)
        else
          thread_redirect_url(merged_opts.symbolize_keys)
        end
      redirect_to next_url, notice: "Sequence moved to thread.", turbo_frame: "_top"
    else
      respond_move_sequence_failure(err_msg)
    end
  end

  def thread_move_bundle_to_thread
    source_thread = @sequence
    bundle_id = resolve_bundle_id_from_param(params[:bundle_id])
    target_tid = resolve_thread_id_from_param(params[:target_thread_id])

    if bundle_id.blank? || target_tid.blank?
      respond_move_sequence_failure("Invalid request.")
      return
    end

    target_thread = @project.sequences.threads.find_by(id: target_tid)
    unless target_thread && target_thread.id != source_thread.id
      respond_move_sequence_failure("Invalid target thread.")
      return
    end

    bundle = @project.sequences.bundles.find_by(id: bundle_id)
    unless bundle
      respond_move_sequence_failure("Bundle not found.")
      return
    end

    pairs = source_thread.strand_step_pairs
    unless pairs.index([:bundle, bundle_id])
      respond_move_sequence_failure("Bundle is not on this strand.")
      return
    end

    pipeline_ids = bundle.pipeline_generative_sequence_ids

    pipeline_ids.each do |gen_id|
      if ThreadNode.exists?(
        parent_thread_id: source_thread.id,
        parent_generative_sequence_id: gen_id,
        child_thread_id: target_thread.id
      )
        respond_move_sequence_failure("Cannot move a bundle into a thread branched from a sequence in that bundle.")
        return
      end
    end

    dest_tid = target_tid
    err_msg = nil
    ActiveRecord::Base.transaction do
      source_pairs = pairs.reject { |k, sid| k == :bundle && sid == bundle_id }
      unless strand_pairs_referential_integrity?(source_pairs)
        err_msg = "Cannot update source strand."
        raise ActiveRecord::Rollback
      end

      source_thread.steps_data =
        source_pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
      unless source_thread.save
        err_msg = source_thread.errors.full_messages.to_sentence.presence || "Could not update source strand."
        raise ActiveRecord::Rollback
      end

      tgt_flat = target_thread.flattened_generative_sequence_ids_on_strand
      if pipeline_ids.any? { |sid| tgt_flat.include?(sid) }
        err_msg = "A sequence in this bundle is already on the target strand."
        raise ActiveRecord::Rollback
      end

      if target_thread.strand_step_pairs.include?([:bundle, bundle_id])
        err_msg = "Bundle is already on the target strand."
        raise ActiveRecord::Rollback
      end

      new_target_pairs = target_thread.strand_step_pairs + [[:bundle, bundle_id]]
      unless strand_pairs_referential_integrity?(new_target_pairs)
        err_msg = "Cannot add bundle to the target strand."
        raise ActiveRecord::Rollback
      end

      target_thread.steps_data =
        new_target_pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
      unless target_thread.save
        err_msg = target_thread.errors.full_messages.to_sentence.presence || "Could not update target strand."
        raise ActiveRecord::Rollback
      end

      pipeline_ids.each do |gen_id|
        err_msg = migrate_thread_nodes_for_anchor!(
          source_thread: source_thread,
          target_thread: target_thread,
          anchor_sequence_id: gen_id,
          anchor_bundle_id: bundle_id
        )
        if err_msg.present?
          raise ActiveRecord::Rollback
        end
      end
    end

    if err_msg.blank?
      dest_thread = target_thread
      bundle = @project.sequences.bundles.find(bundle_id)
      merged_opts =
        workspace_editor_redirect_options.stringify_keys.merge(
          "weave_thread" => dest_thread.public_id,
          "focus_bundle_id" => bundle.public_id,
          "focus_transformation_id" => "",
          "open_threads" => move_sequence_redirect_open_threads(dest_thread.public_id)
        )
      ref = params[:redirect_to].to_s
      next_url =
        if ref.start_with?("/") && !ref.include?("..")
          merge_query_for_url("#{request.protocol}#{request.host_with_port}#{ref}", merged_opts)
        else
          thread_redirect_url(merged_opts.symbolize_keys)
        end
      redirect_to next_url, notice: "Bundle moved to thread.", turbo_frame: "_top"
    else
      respond_move_sequence_failure(err_msg)
    end
  end

  def thread_attach_branch_thread
    child_tid = resolve_thread_id_from_param(params[:child_thread_id])
    anchor_sid = resolve_generative_sequence_id_from_param(params[:anchor_sequence_id])
    anchor_bid = resolve_bundle_id_from_param(params[:anchor_bundle_id])

    if child_tid.blank? || anchor_sid.blank?
      respond_move_sequence_failure("Invalid request.")
      return
    end

    child_thread = @project.sequences.threads.find_by(id: child_tid)
    unless child_thread && child_thread.id != @sequence.id
      respond_move_sequence_failure("Invalid branch thread.")
      return
    end

    if child_thread.is_genesis? || child_thread.is_orphans?
      respond_move_sequence_failure("Cannot reattach this thread.")
      return
    end

    node = ThreadNode.find_by(child_thread_id: child_tid)
    unless node
      respond_move_sequence_failure("Thread is not branched.")
      return
    end

    unless @sequence.flattened_generative_sequence_ids_on_strand.include?(anchor_sid)
      respond_move_sequence_failure("Anchor is not on this strand.")
      return
    end

    if anchor_bid
      bundle = @project.sequences.bundles.find_by(id: anchor_bid)
      unless bundle && @sequence.thread_bundle_ids.include?(anchor_bid) && bundle.pipeline_generative_sequence_ids.include?(anchor_sid)
        respond_move_sequence_failure("Invalid bundle anchor.")
        return
      end
    elsif @sequence.bundle_containing_generative_sequence(anchor_sid) &&
          @sequence.thread_direct_generative_sequence_ids.exclude?(anchor_sid)
      respond_move_sequence_failure("Specify bundle for this anchor.")
      return
    end

    if thread_branch_attach_would_cycle?(child_thread, @sequence)
      respond_move_sequence_failure("Cannot attach branch: would create a cycle.")
      return
    end

    if node.parent_thread_id == @sequence.id &&
        node.parent_generative_sequence_id == anchor_sid &&
        (node.parent_bundle_id || 0) == (anchor_bid || 0)
      respond_move_sequence_failure("Already attached at this anchor.")
      return
    end

    old_parent_id = node.parent_thread_id

    sibling_max =
      ThreadNode
      .where(parent_thread_id: @sequence.id, parent_generative_sequence_id: anchor_sid)
      .where.not(id: node.id)
      .maximum(:child_order)
      .to_i

    err_msg = nil
    ActiveRecord::Base.transaction do
      node.parent_thread_id = @sequence.id
      node.parent_generative_sequence_id = anchor_sid
      node.parent_bundle_id = anchor_bid
      node.child_order = sibling_max + 1
      if node.save
        nil
      else
        err_msg = node.errors.full_messages.to_sentence.presence || "Could not attach thread."
        raise ActiveRecord::Rollback
      end
    end

    if err_msg.blank?
      child_thread = @project.sequences.threads.find(child_tid)
      merged_opts =
        workspace_editor_redirect_options.stringify_keys.merge(
          "weave_thread" => @sequence.public_id,
          "open_threads" => attach_branch_redirect_open_threads(@sequence.public_id, thread_public_id_for_id(old_parent_id), child_thread.public_id)
        )
      ref = params[:redirect_to].to_s
      next_url =
        if ref.start_with?("/") && !ref.include?("..")
          merge_query_for_url("#{request.protocol}#{request.host_with_port}#{ref}", merged_opts)
        else
          thread_redirect_url(merged_opts.symbolize_keys)
        end
      redirect_to next_url, notice: "Thread branch attached.", turbo_frame: "_top"
    else
      respond_move_sequence_failure(err_msg)
    end
  end

  private

  def apply_move_sequence_off_strand_step!(source_thread, gen_id)
    pairs = source_thread.strand_step_pairs
    unless pairs.index([:sequence, gen_id])
      return "Sequence is not on this strand."
    end

    new_pairs = pairs.reject { |k, sid| k == :sequence && sid == gen_id }
    unless strand_pairs_referential_integrity?(new_pairs)
      return "Cannot update source strand."
    end

    source_thread.steps_data =
      new_pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
    source_thread.save ? nil : (source_thread.errors.full_messages.to_sentence.presence || "Could not update source strand.")
  end

  def apply_move_sequence_off_bundle!(source_thread, bundle_id, gen)
    bundle = @project.sequences.bundles.find_by(id: bundle_id)
    unless bundle && gen
      return "Bundle or sequence not found."
    end

    pairs = source_thread.strand_step_pairs
    unless pairs.index([:bundle, bundle.id])
      return "Bundle is not on this strand."
    end

    pipeline_ids = bundle.pipeline_generative_sequence_ids
    unless pipeline_ids.include?(gen.id)
      return "Sequence is not in this bundle."
    end

    remaining_ids = pipeline_ids.reject { |sid| sid == gen.id }
    new_bundle_steps = Array.wrap(bundle.steps_data).reject do |raw|
      raw.is_a?(Hash) && raw.stringify_keys["sequence_id"].to_i == gen.id
    end

    pairs_work = pairs.dup
    bundle_idx = pairs_work.index([:bundle, bundle.id])
    return "Could not update strand." unless bundle_idx

    if remaining_ids.empty?
      pairs_work.delete_at(bundle_idx)
    elsif remaining_ids.size == 1
      pairs_work[bundle_idx] = [:sequence, remaining_ids.first]
    end

    unless strand_pairs_referential_integrity?(pairs_work)
      return "Would create a duplicate entry on the source strand."
    end

    if remaining_ids.size >= 2
      bundle.steps_data = new_bundle_steps
      unless bundle.save
        return bundle.errors.full_messages.to_sentence.presence || "Could not update bundle."
      end
    end

    source_thread.steps_data =
      pairs_work.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
    unless source_thread.save
      return source_thread.errors.full_messages.to_sentence.presence || "Could not update source strand."
    end

    if remaining_ids.size < 2
      unless bundle.destroy
        return bundle.errors.full_messages.to_sentence.presence || "Could not remove bundle."
      end
    end

    nil
  end

  def move_sequence_redirect_open_threads(include_thread_public_id)
    ids = filter_valid_thread_public_ids(
      params[:open_threads].to_s.split(",").filter_map { |pid| parse_sequence_public_id(pid) }
    )
    include_pid = parse_sequence_public_id(include_thread_public_id)
    ids << include_pid if include_pid.present? && ids.exclude?(include_pid)
    ids.join(",")
  end

  # After reattaching a branch, keep strip panels for old parent, new parent, and the child thread open when possible.
  def attach_branch_redirect_open_threads(new_parent_public_id, old_parent_public_id, child_thread_public_id)
    ids = filter_valid_thread_public_ids(
      params[:open_threads].to_s.split(",").filter_map { |pid| parse_sequence_public_id(pid) }
    )
    [new_parent_public_id, old_parent_public_id, child_thread_public_id].each do |pid|
      pid = parse_sequence_public_id(pid)
      next if pid.blank?

      ids << pid unless ids.include?(pid)
    end
    ids.join(",")
  end

  def thread_branch_attach_would_cycle?(child_thread, parent_thread)
    seen = {}
    cur = parent_thread
    while cur
      return true if cur.id == child_thread.id
      return true if seen[cur.id]

      seen[cur.id] = true
      node = ThreadNode.find_by(child_thread_id: cur.id)
      cur = node&.parent_thread
    end
    false
  end

  # Re-parent branch threads anchored on +anchor_sequence_id+ from source to target when the anchor moves.
  # Returns an error message on failure, nil on success.
  def migrate_thread_nodes_for_anchor!(source_thread:, target_thread:, anchor_sequence_id:, anchor_bundle_id: nil)
    bid = anchor_bundle_id.to_i
    bid = nil unless bid.positive?

    nodes = ThreadNode
      .where(parent_thread_id: source_thread.id, parent_generative_sequence_id: anchor_sequence_id)
      .order(:child_order, :id)
      .to_a
    return nil if nodes.empty?

    sibling_max = ThreadNode
      .where(parent_thread_id: target_thread.id, parent_generative_sequence_id: anchor_sequence_id)
      .maximum(:child_order)
      .to_i

    nodes.each do |node|
      if thread_branch_attach_would_cycle?(node.child_thread, target_thread)
        return "Cannot move: would create a cycle with branch thread #{node.child_thread.title}."
      end

      sibling_max += 1
      unless node.update(
        parent_thread_id: target_thread.id,
        parent_generative_sequence_id: anchor_sequence_id,
        parent_bundle_id: bid,
        child_order: sibling_max
      )
        return node.errors.full_messages.to_sentence.presence || "Could not migrate branch thread."
      end
    end

    nil
  end

  def respond_move_sequence_failure(message)
    if workspace_autosave_request?
      head :unprocessable_entity
    else
      redirect_to thread_redirect_url, alert: message
    end
  end

  def apply_adjacent_strand_merge!(project, thread, pairs, left_idx, left, right)
    suffix = pairs[(left_idx + 2)..] || []
    merged_tuple, absorbed_bundle_id =
      case [left[0], right[0]]
      when [:sequence, :sequence]
        bid = create_bundle_for_two_sequences!(project, left[1], right[1])
        return [nil, "Could not create bundle."] unless bid

        [[:bundle, bid], nil]
      when [:sequence, :bundle]
        ok, err = prepend_sequence_to_bundle_pipeline!(project, right[1], left[1])
        return [nil, err] unless ok

        [[:bundle, right[1]], nil]
      when [:bundle, :sequence]
        ok, err = append_sequence_to_bundle_pipeline!(project, left[1], right[1])
        return [nil, err] unless ok

        [[:bundle, left[1]], nil]
      when [:bundle, :bundle]
        ok, err = merge_two_bundles_on_strand!(project, left[1], right[1])
        return [nil, err] unless ok

        [[:bundle, left[1]], right[1]]
      else
        return [nil, "Unsupported merge."]
      end

    new_pairs = pairs[0...left_idx] + [merged_tuple] + suffix
    unless strand_pairs_referential_integrity?(new_pairs)
      return [nil, "Would create a duplicate entry on the strand."]
    end

    thread.steps_data =
      new_pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
    unless thread.save
      return [nil, thread.errors.full_messages.to_sentence.presence || "Could not update strand."]
    end

    if absorbed_bundle_id
      doomed = project.sequences.bundles.find_by(id: absorbed_bundle_id)
      if doomed && !doomed.destroy
        return [nil, doomed.errors.full_messages.to_sentence.presence || "Could not remove merged bundle."]
      end
    end

    [merged_tuple[1], nil]
  end

  def create_bundle_for_two_sequences!(project, seq_a_id, seq_b_id)
    gen_a = project.sequences.generative_sequences.find_by(id: seq_a_id)
    gen_b = project.sequences.generative_sequences.find_by(id: seq_b_id)
    return nil unless gen_a && gen_b

    position = project.sequences.bundles.maximum(:position).to_i + 1
    bundle = project.sequences.create!(
      kind: :bundle,
      title: Sequence::BUNDLE_DEFAULT_TITLE,
      intent: Sequence::BUNDLE_DEFAULT_INTENT,
      position: position,
      steps_data: [{ "sequence_id" => seq_a_id }, { "sequence_id" => seq_b_id }],
      is_term: false
    )
    bundle.id
  rescue ActiveRecord::RecordInvalid
    nil
  end

  def prepend_sequence_to_bundle_pipeline!(project, bundle_id, sequence_id)
    bundle = project.sequences.bundles.find_by(id: bundle_id)
    gen = project.sequences.generative_sequences.find_by(id: sequence_id)
    return [false, "Bundle or sequence not found."] unless bundle && gen

    ids = bundle.pipeline_generative_sequence_ids
    return [false, "Sequence is already in this bundle."] if ids.include?(sequence_id)

    new_ids = [sequence_id] + ids
    bundle.steps_data = new_ids.map { |sid| { "sequence_id" => sid } }
    bundle.save ? [true, nil] : [false, bundle.errors.full_messages.to_sentence.presence || "Could not update bundle."]
  end

  def append_sequence_to_bundle_pipeline!(project, bundle_id, sequence_id)
    bundle = project.sequences.bundles.find_by(id: bundle_id)
    gen = project.sequences.generative_sequences.find_by(id: sequence_id)
    return [false, "Bundle or sequence not found."] unless bundle && gen

    ids = bundle.pipeline_generative_sequence_ids
    return [false, "Sequence is already in this bundle."] if ids.include?(sequence_id)

    new_ids = ids + [sequence_id]
    bundle.steps_data = new_ids.map { |sid| { "sequence_id" => sid } }
    bundle.save ? [true, nil] : [false, bundle.errors.full_messages.to_sentence.presence || "Could not update bundle."]
  end

  def merge_two_bundles_on_strand!(project, bundle_a_id, bundle_b_id)
    a = project.sequences.bundles.find_by(id: bundle_a_id)
    b = project.sequences.bundles.find_by(id: bundle_b_id)
    return [false, "Bundle not found."] unless a && b

    ThreadNode.where(parent_bundle_id: b.id).update_all(parent_bundle_id: a.id)

    merged_ids = a.pipeline_generative_sequence_ids + b.pipeline_generative_sequence_ids
    a.steps_data = merged_ids.map { |sid| { "sequence_id" => sid } }
    unless a.save
      return [false, a.errors.full_messages.to_sentence.presence || "Could not update bundle."]
    end

    prereqs = (a.prerequisite_bundle_ids + b.prerequisite_bundle_ids).uniq - [a.id, b.id]
    unless a.sync_prerequisite_dependencies!(prereqs)
      return [false, a.errors.full_messages.to_sentence.presence || "Could not merge prerequisites."]
    end

    [true, nil]
  end

  def parse_strand_step_token_from_param
    parse_strand_step_token_from_public_id_param
  end

  def respond_merge_failure(message)
    if workspace_autosave_request?
      head :unprocessable_entity
    else
      redirect_to thread_redirect_url, alert: message
    end
  end

  def set_thread_sequence
    @sequence = find_project_thread_by_public_id(params[:id])
    return if @sequence

    redirect_to open_project_path(@project), alert: "Thread not found."
    nil
  end

  def thread_insert_sequence_error_message(new_seq)
    new_seq&.errors&.full_messages&.to_sentence.presence ||
      @sequence.errors.full_messages.to_sentence.presence ||
      "Could not add sequence."
  end

  def thread_insert_sequence_autosave_json(new_seq, strand_was_empty:)
    ensure_thread_insert_render_context!

    @sequence.reload
    strand_steps = @sequence.ordered_steps
    row_index = strand_steps.index { |row| row.sequence_id == new_seq.id }
    row = strand_steps[row_index]
    editor_return_path = thread_insert_editor_return_path
    embed_query = workspace_editor_redirect_options.except(:focus_bundle_id, :focus_transformation_id)
    scope_h = thread_insert_scope_hash
    strand_branch_map = @sequence.branch_child_threads_by_anchor_generative_sequence_id
    insert = params[:insert].to_s

    payload = {
      sequence_public_id: new_seq.public_id,
      step_key: row.step_key,
      row_index: row_index,
      insert_position: insert,
      anchor_step_key: thread_insert_anchor_step_key(insert)
    }

    unless strand_was_empty
      payload[:index_row_html] = render_to_string(
        partial: "sequences/workspace_thread_strand_step_row",
        formats: [:html],
        locals: {
          row: row,
          row_index: row_index,
          strand_steps: strand_steps,
          strand_thread: @sequence,
          editor_return_path: editor_return_path,
          show_view_in_menu: true,
          branch_child_threads_by_anchor: strand_branch_map,
          thread_index_embed_query: embed_query
        }
      )
      payload[:editor_child_html] = render_to_string(
        partial: "sequences/workspace_thread_strand_editor_child",
        formats: [:html],
        locals: {
          row: row,
          row_index: row_index,
          strand_steps: strand_steps,
          strand_step_number: row_index + 1,
          strand_thread: @sequence,
          editor_return_path: editor_return_path,
          embed_query: embed_query
        }
      )
    end

    if strand_was_empty
      payload[:strand_shell_html] = render_to_string(
        partial: "sequences/workspace_thread_panel_strand_shell",
        formats: [:html],
        locals: {
          panel_thread: @sequence,
          strand_steps: strand_steps,
          embed_query: embed_query,
          editor_return_path: editor_return_path,
          selected_weave_thread_id: @selected_weave_thread_id,
          workspace_thread_scope_hash: scope_h
        }
      )
    end

    payload
  end

  def ensure_thread_insert_render_context!
    preload_workspace_public_ids!
    @selected_weave_thread_id =
      parse_sequence_public_id(params[:weave_thread]).presence || @sequence.public_id
    @thread_panel_partner_thread = resolve_thread_panel_partner_thread
  end

  def thread_insert_editor_return_path
    ref = params[:redirect_to].to_s
    return ref if ref.start_with?("/") && !ref.include?("..")

    request.fullpath
  end

  def thread_insert_scope_hash
    wt = @selected_weave_thread_id
    return {} unless wt.present?

    h = { weave_thread: wt }
    open_list = parse_open_threads_param(params[:open_threads])
    h[:open_threads] = open_list.join(",") if open_list.any?
    tp = parse_sequence_public_id(params[:thread_partner])
    if tp.present? && thread_partner_link_valid?(tp, wt)
      h[:thread_partner] = tp
    end
    h
  end

  def thread_insert_anchor_step_key(insert)
    return nil unless %w[before after].include?(insert)

    kind_prefix = params[:relative_kind].to_s == "bundle" ? "b" : "s"
    pub = parse_sequence_public_id(params[:relative_to_id])
    return nil if pub.blank?

    "#{kind_prefix}:#{pub}"
  end

  def respond_to_paste_failure(message)
    if workspace_autosave_request?
      render json: { error: message }, status: :unprocessable_entity
    else
      redirect_to thread_redirect_url, alert: message
    end
  end

  def respond_to_paste_sequence_result(result, strand_was_empty: false)
    seq = result.sequence
    if workspace_autosave_request?
      if result.insert == "replace"
        render json: thread_paste_sequence_replace_autosave_json(seq), status: :ok
      else
        render json: thread_paste_sequence_insert_autosave_json(seq, insert: result.insert,
                                                                strand_was_empty: strand_was_empty),
               status: :created
      end
    elsif result.insert == "replace"
      redirect_to thread_redirect_url(focus_transformation_id: seq.public_id), notice: "Sequence replaced."
    else
      redirect_to thread_redirect_url(focus_transformation_id: seq.public_id), notice: "Sequence pasted."
    end
  end

  def respond_to_paste_bundle_result(result, strand_was_empty: false)
    bundle = result.bundle
    if workspace_autosave_request?
      render json: thread_paste_bundle_insert_autosave_json(bundle, insert: result.insert,
                                                             strand_was_empty: strand_was_empty),
             status: :created
    else
      redirect_to thread_redirect_url(focus_bundle_id: bundle.public_id), notice: "Bundle pasted."
    end
  end

  def thread_paste_sequence_insert_autosave_json(new_seq, insert:, strand_was_empty: false)
    ensure_thread_insert_render_context!
    @sequence.reload
    strand_steps = @sequence.ordered_steps
    row_index = strand_steps.index { |row| row.sequence_id == new_seq.id }
    row = strand_steps[row_index]
    editor_return_path = thread_insert_editor_return_path
    embed_query = workspace_editor_redirect_options.except(:focus_bundle_id, :focus_transformation_id)
    scope_h = thread_insert_scope_hash
    strand_branch_map = @sequence.branch_child_threads_by_anchor_generative_sequence_id

    payload = {
      sequence_public_id: new_seq.public_id,
      step_key: row.step_key,
      row_index: row_index,
      insert_position: insert,
      anchor_step_key: thread_insert_anchor_step_key(insert)
    }

    unless strand_was_empty
      payload[:index_row_html] = render_to_string(
        partial: "sequences/workspace_thread_strand_step_row",
        formats: [:html],
        locals: {
          row: row,
          row_index: row_index,
          strand_steps: strand_steps,
          strand_thread: @sequence,
          editor_return_path: editor_return_path,
          show_view_in_menu: true,
          branch_child_threads_by_anchor: strand_branch_map,
          thread_index_embed_query: embed_query
        }
      )
      payload[:editor_child_html] = render_to_string(
        partial: "sequences/workspace_thread_strand_editor_child",
        formats: [:html],
        locals: {
          row: row,
          row_index: row_index,
          strand_steps: strand_steps,
          strand_step_number: row_index + 1,
          strand_thread: @sequence,
          editor_return_path: editor_return_path,
          embed_query: embed_query
        }
      )
    end

    if strand_was_empty
      payload[:strand_shell_html] = render_to_string(
        partial: "sequences/workspace_thread_panel_strand_shell",
        formats: [:html],
        locals: {
          panel_thread: @sequence,
          strand_steps: strand_steps,
          embed_query: embed_query,
          editor_return_path: editor_return_path,
          selected_weave_thread_id: @selected_weave_thread_id,
          workspace_thread_scope_hash: scope_h
        }
      )
    end

    payload
  end

  def thread_paste_sequence_replace_autosave_json(target_seq)
    ensure_thread_insert_render_context!
    @sequence.reload
    strand_steps = @sequence.ordered_steps
    row = strand_steps.find { |r| r.sequence_id == target_seq.id }
    row_index = strand_steps.index(row)
    editor_return_path = thread_insert_editor_return_path
    embed_query = workspace_editor_redirect_options.except(:focus_bundle_id, :focus_transformation_id)

    payload = {
      replace: true,
      sequence_public_id: target_seq.public_id,
      step_key: row&.step_key
    }

    if row
      payload[:editor_child_html] = render_to_string(
        partial: "sequences/workspace_thread_strand_editor_child",
        formats: [:html],
        locals: {
          row: row,
          row_index: row_index,
          strand_steps: strand_steps,
          strand_step_number: row_index + 1,
          strand_thread: @sequence,
          editor_return_path: editor_return_path,
          embed_query: embed_query
        }
      )
    end

    payload
  end

  def thread_paste_bundle_insert_autosave_json(new_bundle, insert:, strand_was_empty: false)
    ensure_thread_insert_render_context!
    @sequence.reload
    strand_steps = @sequence.ordered_steps
    row_index = strand_steps.index { |row| row.bundle_id == new_bundle.id }
    row = strand_steps[row_index]
    editor_return_path = thread_insert_editor_return_path
    embed_query = workspace_editor_redirect_options.except(:focus_bundle_id, :focus_transformation_id)
    scope_h = thread_insert_scope_hash
    strand_branch_map = @sequence.branch_child_threads_by_anchor_generative_sequence_id

    payload = {
      bundle_public_id: new_bundle.public_id,
      step_key: row.step_key,
      row_index: row_index,
      insert_position: insert,
      anchor_step_key: thread_insert_anchor_step_key(insert)
    }

    unless strand_was_empty
      payload[:index_row_html] = render_to_string(
        partial: "sequences/workspace_thread_strand_step_row",
        formats: [:html],
        locals: {
          row: row,
          row_index: row_index,
          strand_steps: strand_steps,
          strand_thread: @sequence,
          editor_return_path: editor_return_path,
          show_view_in_menu: true,
          branch_child_threads_by_anchor: strand_branch_map,
          thread_index_embed_query: embed_query
        }
      )
      payload[:editor_child_html] = render_to_string(
        partial: "sequences/workspace_thread_strand_editor_child",
        formats: [:html],
        locals: {
          row: row,
          row_index: row_index,
          strand_steps: strand_steps,
          strand_step_number: row_index + 1,
          strand_thread: @sequence,
          editor_return_path: editor_return_path,
          embed_query: embed_query
        }
      )
    end

    if strand_was_empty
      payload[:strand_shell_html] = render_to_string(
        partial: "sequences/workspace_thread_panel_strand_shell",
        formats: [:html],
        locals: {
          panel_thread: @sequence,
          strand_steps: strand_steps,
          embed_query: embed_query,
          editor_return_path: editor_return_path,
          selected_weave_thread_id: @selected_weave_thread_id,
          workspace_thread_scope_hash: scope_h
        }
      )
    end

    payload
  end

  # Accepts strand_step_tokens[] as "b:public_id" / "s:public_id", or strand_steps as JSON pairs, or legacy bundle_ids.
  def parse_strand_step_pairs_param
    parse_strand_step_pairs_from_public_id_param
  end

  def reorder_pairs_valid?(current, next_pairs)
    return false if current.length != next_pairs.length
    return false if next_pairs.length != next_pairs.uniq { |k, id| [k, id] }.length

    current.sort_by { |k, id| [k.to_s, id] } == next_pairs.sort_by { |k, id| [k.to_s, id] }
  end

  def unbundle_success_redirect_url(bundle_id, extras, bundle_destroyed:, bundle_public_id: nil)
    extras_sym = extras.compact.symbolize_keys
    extras_sym[:focus_bundle_id] = nil if bundle_destroyed

    ref = params[:redirect_to].to_s
    bundle_public_id ||= parse_sequence_public_id(params[:bundle_id])
    if bundle_destroyed && bundle_public_id.present? && ref.start_with?("/") && !ref.include?("..")
      uri = URI.parse("#{request.protocol}#{request.host_with_port}#{ref}")
      if uri.path == edit_project_bundle_path(@project, bundle_public_id)
        ref_q = Rack::Utils.parse_nested_query(uri.query.to_s).symbolize_keys
        merged = workspace_editor_redirect_options.merge(ref_q).merge(extras_sym)
        return merge_query_for_url(open_project_path(@project), merged)
      end
    end

    thread_redirect_url(extras_sym)
  end

  def thread_redirect_url(extra = {})
    merged = workspace_editor_redirect_options.merge(extra.compact)
    ref = params[:redirect_to].to_s
    if ref.start_with?("/") && !ref.include?("..")
      return merge_query_for_url("#{request.protocol}#{request.host_with_port}#{ref}", merged)
    end

    ref_url = request.headers["Referer"].presence
    if ref_url.present?
      begin
        uri = URI.parse(ref_url)
        if uri.host == request.host || uri.relative?
          return merge_query_for_url(ref_url, merged)
        end
      rescue URI::InvalidURIError
        nil
      end
    end

    merge_query_for_url(open_project_path(@project), merged)
  end

  def merge_query_for_url(url, extra)
    uri = URI.parse(url)
    q = Rack::Utils.parse_nested_query(uri.query.to_s)
    extra.each do |k, v|
      if v.nil? || v.to_s.empty?
        q.delete(k.to_s)
        next
      end
      q[k.to_s] = v.to_s
    end
    uri.query = q.to_query.presence
    uri.to_s
  end

  def respond_unbundle_failure(message)
    if workspace_autosave_request?
      head :unprocessable_entity
    else
      redirect_to thread_redirect_url, alert: message
    end
  end

  def strand_pairs_referential_integrity?(pairs)
    seq_ids = pairs.filter_map { |k, id| id if k == :sequence }
    return false if seq_ids.size != seq_ids.uniq.size

    bundle_ids = pairs.filter_map { |k, id| id if k == :bundle }
    bundle_ids.size == bundle_ids.uniq.size
  end

  def fork_open_threads_param(parent_thread_id, child_thread_id)
    ids = parse_open_threads_param(params[:open_threads].to_s)
    if ids.empty?
      partner = find_project_thread_by_public_id(params[:thread_partner])
      weave = find_project_thread_by_public_id(params[:weave_thread])
      ids = [partner&.public_id, weave&.public_id].compact.uniq
    end

    parent_public_id = @project.sequences.threads.find(parent_thread_id).public_id
    child_public_id = @project.sequences.threads.find(child_thread_id).public_id

    ids << parent_public_id unless ids.include?(parent_public_id)
    ids.reject! { |pid| pid == child_public_id }

    if (idx = ids.index(parent_public_id))
      ids.insert(idx + 1, child_public_id)
    else
      ids << child_public_id
    end

    ids.join(",")
  end
end
