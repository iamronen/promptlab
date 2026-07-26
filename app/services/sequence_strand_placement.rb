# frozen_string_literal: true

# Places generative sequences and bundles onto a thread strand (append at end).
class SequenceStrandPlacement
  class << self
    def append_end!(thread, kind:, artifact_id:)
      pair = [kind, artifact_id]
      pairs = thread.strand_step_pairs + [pair]
      thread.steps_data = pairs_to_steps_data(pairs)
      thread.save!
    end

    def resolve_host_thread(project, weave_thread_public_id: nil, fallback_host_thread: nil)
      if weave_thread_public_id.present?
        thread = project.sequences.threads.find_by(public_id: weave_thread_public_id.to_s.strip)
        return thread if thread
      end

      return fallback_host_thread if fallback_host_thread

      project.ensure_orphans_thread
    end

    def attach_generative!(project, sequence, weave_thread_public_id: nil, fallback_host_thread: nil)
      return if sequence.is_term?

      host =
        resolve_host_thread(
          project,
          weave_thread_public_id: weave_thread_public_id,
          fallback_host_thread: fallback_host_thread
        )
      append_end!(host, kind: :sequence, artifact_id: sequence.id)
      host
    end

    def attach_bundle!(project, bundle, weave_thread_public_id: nil, fallback_host_thread: nil)
      host =
        resolve_host_thread(
          project,
          weave_thread_public_id: weave_thread_public_id,
          fallback_host_thread: fallback_host_thread
        )
      append_end!(host, kind: :bundle, artifact_id: bundle.id)
      host
    end

    private

    def pairs_to_steps_data(pairs)
      pairs.map { |k, sid| k == :bundle ? { "bundle_id" => sid } : { "sequence_id" => sid } }
    end
  end
end
