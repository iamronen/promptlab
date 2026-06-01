# frozen_string_literal: true

require "test_helper"

class WeaveThreadOrphanReparentTest < ActiveSupport::TestCase
  setup do
    @user = users(:alice)
    @project = Project.create!(name: "Orphan reparent", user: @user)
    @genesis = @project.genesis_thread
    @orphans = @project.orphans_thread
    @anchor = @project.sequences.create!(
      kind: :sequence,
      title: "Anchor",
      intent: "a",
      position: 1,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => @anchor.id }])
  end

  test "unanchored_threads lists branch threads without inbound ThreadNode" do
    branch = create_branch_thread(title: "Orphan branch")
    assert_includes WeaveThreadOrphanReparent.unanchored_threads(@project), branch
    assert_not_includes WeaveThreadOrphanReparent.unanchored_threads(@project), @genesis
    assert_not_includes WeaveThreadOrphanReparent.unanchored_threads(@project), @orphans
  end

  test "reanchor! attaches child under parent at anchor sequence" do
    branch = create_branch_thread(title: "Detached")
    node = WeaveThreadOrphanReparent.reanchor!(
      child_thread: branch,
      parent_thread: @genesis,
      anchor_sequence: @anchor
    )
    assert_equal @genesis.id, node.parent_thread_id
    assert_equal @anchor.id, node.parent_generative_sequence_id
    assert_equal branch.id, node.child_thread_id
    assert_not_includes WeaveThreadOrphanReparent.unanchored_threads(@project), branch
  end

  test "reparent_to_orphans! creates placeholder anchor when orphans strand is empty" do
    branch = create_branch_thread(title: "Needs orphans")
    assert_empty @orphans.strand_step_pairs

    WeaveThreadOrphanReparent.reparent_to_orphans!(branch)

    @orphans.reload
    assert_equal 1, @orphans.strand_step_pairs.size
    node = ThreadNode.find_by!(child_thread_id: branch.id)
    assert_equal @orphans.id, node.parent_thread_id
    assert_equal @orphans.flattened_generative_sequence_ids_on_strand.last, node.parent_generative_sequence_id
  end

  test "destroying anchor sequence reparents branch to orphans" do
    branch = create_branch_thread(title: "Branch")
    ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence_id: @anchor.id,
      child_thread: branch,
      child_order: 1
    )

    assert_difference -> { ThreadNode.where(child_thread_id: branch.id).count }, 0 do
      @anchor.destroy!
    end

    node = ThreadNode.find_by!(child_thread_id: branch.id)
    assert_equal @orphans.id, node.parent_thread_id
    assert_not_equal @anchor.id, node.parent_generative_sequence_id
    assert_not_includes FabricThreadTree.new(@project).root_branches.map { |b| b.thread.id }, branch.id
  end

  test "destroying parent thread reparents child branch to orphans" do
    fork_anchor = @project.sequences.create!(
      kind: :sequence,
      title: "Fork anchor",
      intent: "f",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    branch = create_branch_thread(title: "Child")
    parent_fork = @project.sequences.create!(
      kind: :thread,
      title: "Parent fork",
      intent: "p",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => fork_anchor.id }],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    ThreadNode.create!(
      parent_thread: parent_fork,
      parent_generative_sequence_id: fork_anchor.id,
      child_thread: branch,
      child_order: 1
    )

    parent_fork.destroy!

    node = ThreadNode.find_by!(child_thread_id: branch.id)
    assert_equal @orphans.id, node.parent_thread_id
    assert @project.sequences.threads.where(id: branch.id).exists?
  end

  test "reparent_all_unanchored! fixes every structural orphan branch" do
    b1 = create_branch_thread(title: "One")
    b2 = create_branch_thread(title: "Two")
    assert_equal 2, WeaveThreadOrphanReparent.new(@project).reparent_all_unanchored!
    assert_empty WeaveThreadOrphanReparent.unanchored_threads(@project)
  end

  private

  def create_branch_thread(title:)
    @project.sequences.create!(
      kind: :thread,
      title: title,
      intent: "b",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
  end
end
