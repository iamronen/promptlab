# frozen_string_literal: true

require "test_helper"

class SequencesControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:alice)
    @project = Project.create!(name: "Sequences project", user: users(:alice))
    @sequence = @project.sequences.create!(
      kind: :sequence,
      title: "Multi-step",
      intent: "Test intent",
      position: 1,
      steps_data: [{ "content" => "A" }, { "content" => "B" }, { "content" => "C" }],
      is_term: false
    )
  end

  test "autosave title-only preserves existing multi-step steps_data" do
    patch project_sequence_path(@project, @sequence),
          params: { autosave: "1", sequence: { title: "New title" } },
          as: :json

    assert_response :success
    @sequence.reload
    assert_equal "New title", @sequence.title
    assert_equal 3, @sequence.steps_data.size
    assert_equal %w[A B C], @sequence.steps_data.map { |s| s["content"] }
  end

  test "autosave with partial steps_attributes and no save_steps preserves existing steps" do
    patch project_sequence_path(@project, @sequence),
          params: {
            autosave: "1",
            sequence: {
              title: "New title",
              steps_attributes: {
                "0" => { position: "1", _destroy: "false", content: "only one" }
              }
            }
          },
          as: :json

    assert_response :success
    @sequence.reload
    assert_equal "New title", @sequence.title
    assert_equal 3, @sequence.steps_data.size
    assert_equal %w[A B C], @sequence.steps_data.map { |s| s["content"] }
  end

  test "autosave with save_steps updates step content" do
    patch project_sequence_path(@project, @sequence),
          params: {
            autosave: "1",
            save_steps: "1",
            sequence: {
              title: "Multi-step",
              intent: "Test intent",
              steps_attributes: {
                "0" => { position: "1", _destroy: "false", content: "Alpha" },
                "1" => { position: "2", _destroy: "false", content: "Beta" },
                "2" => { position: "3", _destroy: "false", content: "Gamma" }
              }
            }
          },
          as: :json

    assert_response :success
    @sequence.reload
    assert_equal %w[Alpha Beta Gamma], @sequence.steps_data.map { |s| s["content"] }
  end

  test "edit still resolves sequence when focus_bundle_id mistakenly uses sequence public id" do
    get edit_project_sequence_path(@project, @sequence, focus_bundle_id: @sequence.public_id)

    assert_response :success
    assert_select "input.sequence-title-input[value=?]", @sequence.title
  end

  test "create attaches new sequence to orphans thread when no weave thread" do
    orphans = @project.orphans_thread

    assert_difference -> { @project.sequences.generative_sequences.count }, +1 do
      post project_sequences_path(@project)
    end

    assert_redirected_to edit_project_sequence_path(@project, Sequence.order(:id).last, sidebar: "sequences", weave_thread: orphans.public_id)
    created = @project.sequences.generative_sequences.order(:id).last
    assert_equal orphans, created.strand_host_thread
    assert_includes orphans.reload.strand_step_pairs, [:sequence, created.id]
  end

  test "create attaches new sequence to weave thread when provided" do
    genesis = @project.genesis_thread

    post project_sequences_path(@project, weave_thread: genesis.public_id)

    created = @project.sequences.generative_sequences.order(:id).last
    assert_equal genesis, created.strand_host_thread
    assert_redirected_to edit_project_sequence_path(@project, created, sidebar: "sequences", weave_thread: genesis.public_id)
  end

  test "create does not attach term sequences to a strand" do
    orphans = @project.orphans_thread
    before_pairs = orphans.strand_step_pairs.dup

    post project_sequences_path(@project, sequence: { is_term: true })

    created = @project.sequences.generative_sequences.order(:id).last
    assert created.is_term
    assert_nil created.strand_host_thread
    assert_equal before_pairs, orphans.reload.strand_step_pairs
  end

  test "duplicate attaches copy to source host thread" do
    genesis = @project.genesis_thread
    @sequence.update!(steps_data: [{ "content" => "A" }])
    genesis.update!(steps_data: [{ "sequence_id" => @sequence.id }])

    post duplicate_project_sequence_path(@project, @sequence)

    copy = @project.sequences.generative_sequences.order(:id).last
    assert_not_equal @sequence.id, copy.id
    assert_equal genesis, copy.strand_host_thread
    assert_includes genesis.reload.strand_step_pairs, [:sequence, copy.id]
  end
end
