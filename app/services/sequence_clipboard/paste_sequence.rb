# frozen_string_literal: true

module SequenceClipboard
  class PasteSequence
    include SequenceEditing

    Result = Struct.new(:sequence, :insert, keyword_init: true)

    def initialize(project:, thread:, payload:, insert:, relative_kind: nil, relative_to_id: nil, target_sequence_id: nil,
                   confirmed: false)
      @project = project
      @thread = thread
      @payload = payload
      @insert = insert.to_s
      @relative_kind = relative_kind
      @relative_to_id = relative_to_id
      @target_sequence_id = target_sequence_id
      @confirmed = ActiveModel::Type::Boolean.new.cast(confirmed)
    end

    def call
      case @insert
      when "before", "after"
        insert_on_strand
      when "replace"
        replace_sequence
      else
        raise SequenceClipboardPayload::ParseError, "Invalid insert"
      end
    end

    private

    def insert_on_strand
      new_seq = nil
      ActiveRecord::Base.transaction do
        new_seq = create_generative_sequence_from_payload(@payload)
        pairs = @thread.strand_step_pairs.dup
        token = resolve_anchor_token
        raise SequenceClipboardPayload::ParseError, "Invalid anchor" unless token

        idx = pairs.index(token)
        raise SequenceClipboardPayload::ParseError, "Anchor not on strand" unless idx

        if @insert == "before"
          pairs.insert(idx, [:sequence, new_seq.id])
        else
          pairs.insert(idx + 1, [:sequence, new_seq.id])
        end

        @thread.steps_data = pairs_to_steps_data(pairs)
        raise ActiveRecord::Rollback unless @thread.save
      end

      raise SequenceClipboardPayload::ParseError, "Could not paste sequence" unless new_seq&.persisted?

      Result.new(sequence: new_seq, insert: @insert)
    end

    def replace_sequence
      target = resolve_target_sequence
      raise SequenceClipboardPayload::ParseError, "Target sequence not found" unless target

      unless target.empty_for_copy? || @confirmed
        raise SequenceClipboard::ConfirmationRequired, "Confirmation required to replace non-empty sequence"
      end

      target.update!(
        title: @payload["title"].to_s.presence || Sequence::DEFAULT_TITLE,
        intent: @payload["intent"].to_s.presence || Sequence::DEFAULT_INTENT,
        steps_data: duplicate_steps_data(@payload["steps"])
      )

      Result.new(sequence: target, insert: "replace")
    end

    def resolve_target_sequence
      pub = @target_sequence_id.presence || @relative_to_id
      return nil if pub.blank?

      @project.sequences.generative_sequences.find_by(public_id: pub.to_s.strip)
    end

    def resolve_anchor_token
      kind = @relative_kind.to_s == "bundle" ? :bundle : :sequence
      id =
        if kind == :bundle
          @project.sequences.bundles.find_by(public_id: @relative_to_id.to_s.strip)&.id
        else
          @project.sequences.generative_sequences.find_by(public_id: @relative_to_id.to_s.strip)&.id
        end
      return nil unless id&.positive?

      [kind, id]
    end

    def create_generative_sequence_from_payload(payload)
      position = @project.sequences.generative_sequences.maximum(:position).to_i + 1
      @project.sequences.create!(
        kind: :sequence,
        title: payload["title"].to_s.presence || Sequence::DEFAULT_TITLE,
        intent: payload["intent"].to_s.presence || Sequence::DEFAULT_INTENT,
        position: position,
        steps_data: duplicate_steps_data(payload["steps"]),
        is_term: false
      )
    end

    def pairs_to_steps_data(pairs)
      pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
    end
  end
end
