# frozen_string_literal: true

require "test_helper"

class SequenceStrandPlacementTest < ActiveSupport::TestCase
  setup do
    @project = Project.create!(name: "Placement project", user: users(:alice))
    @genesis = @project.genesis_thread
    @orphans = @project.orphans_thread
  end

  test "attach_generative! appends to weave thread when public id is valid" do
    seq = @project.sequences.create!(
      kind: :sequence,
      title: "New",
      intent: "i",
      position: 1,
      steps_data: [{ "content" => "" }],
      is_term: false
    )

    host =
      SequenceStrandPlacement.attach_generative!(
        @project,
        seq,
        weave_thread_public_id: @genesis.public_id
      )

    assert_equal @genesis, host
    assert_equal @genesis, seq.strand_host_thread
    assert_includes @genesis.reload.strand_step_pairs, [:sequence, seq.id]
  end

  test "attach_generative! falls back to orphans thread when weave thread is missing" do
    seq = @project.sequences.create!(
      kind: :sequence,
      title: "Loose",
      intent: "i",
      position: 1,
      steps_data: [{ "content" => "" }],
      is_term: false
    )

    host = SequenceStrandPlacement.attach_generative!(
      @project,
      seq,
      weave_thread_public_id: "missing-thread-id"
    )

    assert_equal @orphans, host
    assert_equal @orphans, seq.strand_host_thread
  end

  test "attach_generative! uses fallback host thread before orphans" do
    anchor = @project.sequences.create!(
      kind: :sequence,
      title: "Anchor",
      intent: "i",
      position: 1,
      steps_data: [{ "content" => "" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => anchor.id }])

    child = @project.sequences.create!(
      kind: :thread,
      title: "Branch",
      intent: Sequence::THREAD_DEFAULT_INTENT,
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_genesis: false,
      is_orphans: false,
      is_term: false
    )
    ThreadNode.create!(
      parent_thread_id: @genesis.id,
      parent_generative_sequence_id: anchor.id,
      child_thread_id: child.id,
      child_order: 1
    )

    copy = @project.sequences.create!(
      kind: :sequence,
      title: "Copy",
      intent: "i",
      position: 2,
      steps_data: [{ "content" => "" }],
      is_term: false
    )

    host =
      SequenceStrandPlacement.attach_generative!(
        @project,
        copy,
        fallback_host_thread: child
      )

    assert_equal child, host
    assert_equal child, copy.strand_host_thread
  end

  test "attach_bundle! appends bundle to orphans when no weave thread" do
    bundle = @project.sequences.create!(
      kind: :bundle,
      title: "Bundle",
      intent: "i",
      position: 1,
      steps_data: [],
      is_term: false
    )

    host = SequenceStrandPlacement.attach_bundle!(@project, bundle)

    assert_equal @orphans, host
    assert_equal @orphans, bundle.strand_host_thread
  end
end
