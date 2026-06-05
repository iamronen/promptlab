# frozen_string_literal: true

module SequenceClipboard
  class PasteBundle
    include SequenceEditing

    Result = Struct.new(:bundle, :insert, keyword_init: true)

    def initialize(project:, thread:, payload:, insert:, relative_kind: nil, relative_to_id: nil)
      @project = project
      @thread = thread
      @payload = payload
      @insert = insert.to_s
      @relative_kind = relative_kind
      @relative_to_id = relative_to_id
    end

    def call
      raise SequenceClipboardPayload::ParseError, "Invalid insert" unless %w[before after].include?(@insert)

      new_bundle = nil
      ActiveRecord::Base.transaction do
        child_ids = Array(@payload["sequences"]).map do |seq_payload|
          create_generative_sequence_from_body(seq_payload).id
        end

        position = @project.sequences.bundles.maximum(:position).to_i + 1
        desired_title = @payload["title"].to_s.presence || Sequence::BUNDLE_DEFAULT_TITLE
        new_bundle = @project.sequences.create!(
          kind: :bundle,
          title: desired_title,
          intent: Sequence::BUNDLE_DEFAULT_INTENT,
          position: position,
          steps_data: child_ids.map { |sid| { "sequence_id" => sid } },
          is_term: false
        )
        raise ActiveRecord::Rollback unless new_bundle.persisted?

        if new_bundle.title != desired_title
          new_bundle.update_column(:title, desired_title)
        end

        pairs = @thread.strand_step_pairs.dup
        token = resolve_anchor_token
        raise SequenceClipboardPayload::ParseError, "Invalid anchor" unless token

        idx = pairs.index(token)
        raise SequenceClipboardPayload::ParseError, "Anchor not on strand" unless idx

        if @insert == "before"
          pairs.insert(idx, [:bundle, new_bundle.id])
        else
          pairs.insert(idx + 1, [:bundle, new_bundle.id])
        end

        @thread.steps_data = pairs_to_steps_data(pairs)
        raise ActiveRecord::Rollback unless @thread.save
      end

      raise SequenceClipboardPayload::ParseError, "Could not paste bundle" unless new_bundle&.persisted?

      Result.new(bundle: new_bundle, insert: @insert)
    end

    private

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

    def create_generative_sequence_from_body(body)
      position = @project.sequences.generative_sequences.maximum(:position).to_i + 1
      @project.sequences.create!(
        kind: :sequence,
        title: body["title"].to_s.presence || Sequence::DEFAULT_TITLE,
        intent: body["intent"].to_s.presence || Sequence::DEFAULT_INTENT,
        position: position,
        steps_data: duplicate_steps_data(body["steps"]),
        is_term: false
      )
    end

    def pairs_to_steps_data(pairs)
      pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
    end
  end
end
