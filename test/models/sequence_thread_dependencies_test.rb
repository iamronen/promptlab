# frozen_string_literal: true

require "test_helper"

class SequenceThreadDependenciesTest < ActiveSupport::TestCase
  setup do
    @project = Project.create!(name: "WeaveProject", user: users(:alice))
    @genesis = @project.genesis_thread
    @t1 = @project.sequences.create!(
      kind: :bundle,
      title: "T1",
      intent: "a",
      position: 1,
      steps_data: [],
      is_term: false
    )
    @t2 = @project.sequences.create!(
      kind: :bundle,
      title: "T2",
      intent: "b",
      position: 2,
      steps_data: [],
      is_term: false
    )
  end

  test "sync thread_step_bundle rows after thread steps_data update" do
    @genesis.update!(steps_data: [ { "bundle_id" => @t1.id } ])
    deps = SequenceDependency.where(parent_id: @genesis.id, kind: :thread_step_bundle)
    assert_equal 1, deps.count
    assert_equal @t1.id, deps.first.child_id
    assert_equal 1, deps.first.position
  end

  test "destroy bundle removes strand reference from thread" do
    @genesis.update!(steps_data: [ { "bundle_id" => @t1.id }, { "bundle_id" => @t2.id } ])
    assert_equal 2, SequenceDependency.where(parent_id: @genesis.id, kind: :thread_step_bundle).count

    @t1.destroy!

    @genesis.reload
    expected_ids = [ @t2.id ]
    assert_equal expected_ids, @genesis.thread_bundle_ids
    assert_empty SequenceDependency.where(kind: :thread_step_bundle, child_id: @t1.id)
  end

  test "normalizes thread steps_data dedupes bundle ids" do
    @genesis.assign_attributes(
      steps_data: [
        { "bundle_id" => @t1.id },
        { "bundle_id" => @t1.id }
      ]
    )
    @genesis.valid?
    assert_equal 1, @genesis.steps_data.size
  end

  test "unique thread_step_bundle child prevents duplicate thread membership at database" do
    g = @project.sequences.create!(
      kind: :sequence,
      title: "G",
      intent: "g",
      position: 1,
      steps_data: [ { "content" => "x" } ],
      is_term: false
    )
    @t1.update!(steps_data: [ { "sequence_id" => g.id } ])
    @genesis.update!(steps_data: [ { "bundle_id" => @t1.id } ])

    other = @project.sequences.create!(
      kind: :thread,
      title: "Branch",
      intent: "b",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )

    ThreadNode.create!(
      parent_thread_id: @genesis.id,
      parent_bundle_id: @t1.id,
      parent_generative_sequence_id: g.id,
      child_thread_id: other.id,
      child_order: 1
    )

    assert_raises(ActiveRecord::RecordNotUnique) do
      other.update!(steps_data: [ { "bundle_id" => @t1.id } ])
    end
  end

  test "reject is_genesis on non-thread sequence" do
    row = Sequence.new(
      project: @project,
      kind: :bundle,
      title: Sequence::BUNDLE_DEFAULT_TITLE,
      intent: Sequence::BUNDLE_DEFAULT_INTENT,
      position: 9,
      steps_data: [],
      is_term: false,
      is_genesis: true
    )
    assert_not row.valid?
    assert row.errors[:is_genesis].any?
  end

  test "branch_child_threads_by_anchor_generative_sequence_id groups nodes by anchor sequence" do
    g = @project.sequences.create!(
      kind: :sequence,
      title: "Anchor",
      intent: "g",
      position: 3,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    @t1.update!(steps_data: [{ "sequence_id" => g.id }])
    @genesis.update!(steps_data: [{ "bundle_id" => @t1.id }])

    child = @project.sequences.create!(
      kind: :thread,
      title: "Fork A",
      intent: "b",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )

    ThreadNode.create!(
      parent_thread: @genesis,
      parent_bundle: @t1,
      parent_generative_sequence: g,
      child_thread: child,
      child_order: 1
    )

    map = @genesis.reload.branch_child_threads_by_anchor_generative_sequence_id
    assert_equal [child.id], map[g.id].map(&:id)

    assert_equal({}, @t1.reload.branch_child_threads_by_anchor_generative_sequence_id)
  end

  test "move_to_thread_menu_destination_groups is empty for non-thread sequences" do
    groups = @t1.move_to_thread_menu_destination_groups
    assert_empty groups.parents
    assert_empty groups.parallels
    assert_empty groups.children
    assert_empty groups.cousins
    refute @t1.move_to_thread_menu_destinations_any?
  end

  test "move_to_thread_menu_destination_groups is empty for genesis" do
    groups = @genesis.move_to_thread_menu_destination_groups
    assert_empty groups.parents
    assert_empty groups.parallels
    assert_empty groups.children
    assert_empty groups.cousins
    refute @genesis.move_to_thread_menu_destinations_any?
  end

  test "move_to_thread_menu_destination_groups lists parents parallels children and cousins" do
    g_root = @project.sequences.create!(
      kind: :sequence,
      title: "Root anchor",
      intent: "a",
      position: 3,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    g_parent = @project.sequences.create!(
      kind: :sequence,
      title: "Parent anchor",
      intent: "b",
      position: 4,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    g_parallel1 = @project.sequences.create!(
      kind: :sequence,
      title: "Parallel1 anchor",
      intent: "c",
      position: 5,
      steps_data: [{ "content" => "z" }],
      is_term: false
    )
    g_cousin1 = @project.sequences.create!(
      kind: :sequence,
      title: "Cousin1 anchor",
      intent: "d",
      position: 6,
      steps_data: [{ "content" => "w" }],
      is_term: false
    )
    g_cousin2 = @project.sequences.create!(
      kind: :sequence,
      title: "Cousin2 anchor",
      intent: "e",
      position: 7,
      steps_data: [{ "content" => "v" }],
      is_term: false
    )
    g_child1 = @project.sequences.create!(
      kind: :sequence,
      title: "Child1 anchor",
      intent: "f",
      position: 8,
      steps_data: [{ "content" => "u" }],
      is_term: false
    )
    g_child2 = @project.sequences.create!(
      kind: :sequence,
      title: "Child2 anchor",
      intent: "g",
      position: 9,
      steps_data: [{ "content" => "t" }],
      is_term: false
    )

    @genesis.update!(steps_data: [{ "sequence_id" => g_root.id }])

    parent_a = thread_branch!("Parent A", parent: @genesis, anchor: g_root)
    parent_a.update!(steps_data: [
      { "sequence_id" => g_parent.id },
      { "sequence_id" => g_parallel1.id }
    ])

    current = thread_branch!("Current", parent: parent_a, anchor: g_parent)
    current.update!(steps_data: [
      { "sequence_id" => g_child1.id },
      { "sequence_id" => g_child2.id }
    ])
    parallel1 = thread_branch!("Parallel 1", parent: parent_a, anchor: g_parallel1)
    parallel1.update!(steps_data: [
      { "sequence_id" => g_cousin1.id },
      { "sequence_id" => g_cousin2.id }
    ])
    child1 = thread_branch!("Child 1", parent: current, anchor: g_child1)
    child2 = thread_branch!("Child 2", parent: current, anchor: g_child2)
    cousin1 = thread_branch!("Cousin 1", parent: parallel1, anchor: g_cousin1)
    cousin2 = thread_branch!("Cousin 2", parent: parallel1, anchor: g_cousin2)

    groups = current.reload.move_to_thread_menu_destination_groups
    assert_equal [@genesis.id, parent_a.id], groups.parents.map(&:id)
    assert_equal [parallel1.id], groups.parallels.map(&:id)
    assert_equal [child1.id, child2.id], groups.children.map(&:id)
    assert_equal [cousin1.id, cousin2.id], groups.cousins.map(&:id)
    assert current.move_to_thread_menu_destinations_any?

    groups.parents.each { |t| refute_equal current.id, t.id }
    groups.parallels.each { |t| refute_equal current.id, t.id }
    groups.children.each { |t| refute_equal current.id, t.id }
    groups.cousins.each { |t| refute_equal current.id, t.id }
  end

  test "move_to_thread_menu_destinations legacy helper still accepts open_threads" do
    g = @project.sequences.create!(
      kind: :sequence,
      title: "Anchor",
      intent: "g",
      position: 3,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => g.id }])

    other = thread_branch!("Fork", parent: @genesis, anchor: g)

    assert_equal [other.id], @genesis.reload.move_to_thread_menu_destinations(open_threads: [other]).map(&:id)
  end

  test "attach_branch_thread_menu_groups is empty for non-thread" do
    g = @t1.attach_branch_thread_menu_groups(anchor_sequence_id: 1)
    assert_empty g.direct_children
    assert_empty g.grandchildren
    assert_not @t1.attach_branch_thread_menu_relevant?
  end

  test "attach_branch_thread_menu_groups lists direct child threads and respects anchor no-op" do
    g1 = @project.sequences.create!(
      kind: :sequence,
      title: "G1",
      intent: "a",
      position: 5,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "b",
      position: 6,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => g1.id }, { "sequence_id" => g2.id }])

    branch_a = @project.sequences.create!(
      kind: :thread,
      title: "Branch A",
      intent: "t",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    branch_b = @project.sequences.create!(
      kind: :thread,
      title: "Branch B",
      intent: "t",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )

    ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence: g1,
      child_thread: branch_a,
      child_order: 1
    )
    ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence: g2,
      child_thread: branch_b,
      child_order: 1
    )

    genesis = @genesis.reload
    g1_groups = genesis.attach_branch_thread_menu_groups(anchor_sequence_id: g1.id)
    assert_equal [branch_b.id], g1_groups.direct_children.map(&:id), "branch_a already on g1"
    assert_empty g1_groups.grandchildren

    g2_groups = genesis.attach_branch_thread_menu_groups(anchor_sequence_id: g2.id)
    assert_equal [branch_a.id], g2_groups.direct_children.map(&:id)
    assert_empty g2_groups.grandchildren
  end

  test "attach_branch_thread_menu_groups on genesis lists forked child threads" do
    g = @project.sequences.create!(
      kind: :sequence,
      title: "Anchor",
      intent: "g",
      position: 8,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => g.id }])
    child = thread_branch!("Fork", parent: @genesis, anchor: g)

    groups = @genesis.reload.attach_branch_thread_menu_groups(anchor_sequence_id: g.id)
    assert_empty groups.direct_children
    assert_empty groups.grandchildren
    assert @genesis.attach_branch_thread_menu_relevant?
    assert_not @genesis.attach_branch_thread_menu_enabled?(anchor_sequence_id: g.id), "already anchored at g"

    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "b",
      position: 9,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => g.id }, { "sequence_id" => g2.id }])
    other = thread_branch!("Other", parent: @genesis, anchor: g2)

    groups = @genesis.reload.attach_branch_thread_menu_groups(anchor_sequence_id: g.id)
    assert_equal [other.id], groups.direct_children.map(&:id)
    assert_empty groups.grandchildren
  end

  test "attach_branch_thread_menu_groups dedupes and matches bundle anchor no-op" do
    g = @project.sequences.create!(
      kind: :sequence,
      title: "Anchor",
      intent: "g",
      position: 7,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    @t1.update!(steps_data: [{ "sequence_id" => g.id }])
    @genesis.update!(steps_data: [{ "bundle_id" => @t1.id }])

    child = @project.sequences.create!(
      kind: :thread,
      title: "Fork",
      intent: "b",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )

    ThreadNode.create!(
      parent_thread: @genesis,
      parent_bundle: @t1,
      parent_generative_sequence: g,
      child_thread: child,
      child_order: 1
    )

    genesis = @genesis.reload
    empty_groups = genesis.attach_branch_thread_menu_groups(
      anchor_sequence_id: g.id,
      anchor_bundle_id: @t1.id
    )
    assert_empty empty_groups.direct_children
    assert_empty empty_groups.grandchildren

    other = @project.sequences.create!(
      kind: :thread,
      title: "Other",
      intent: "o",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence: g,
      child_thread: other,
      child_order: 2
    )
    # other is a direct strand anchor on genesis — not in bundle context; child is bundle-anchored.
    groups = genesis.attach_branch_thread_menu_groups(
      anchor_sequence_id: g.id,
      anchor_bundle_id: @t1.id
    )
    assert_equal [other.id], groups.direct_children.map(&:id)
    assert_empty groups.grandchildren
  end

  test "attach_branch_thread_menu_groups resolves public_id anchor" do
    g = @project.sequences.create!(
      kind: :sequence,
      title: "Anchor",
      intent: "g",
      position: 10,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "b",
      position: 11,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => g.id }, { "sequence_id" => g2.id }])
    other = thread_branch!("Other", parent: @genesis, anchor: g2)

    by_id = @genesis.reload.attach_branch_thread_menu_groups(anchor_sequence_id: g.id)
    by_public_id = @genesis.attach_branch_thread_menu_groups(anchor_sequence_id: g.public_id)
    assert_equal by_id.direct_children.map(&:id), by_public_id.direct_children.map(&:id)
    assert_equal [other.id], by_public_id.direct_children.map(&:id)
  end

  test "attach_branch_thread_menu_groups lists grandchild in grandchildren tier" do
    g = @project.sequences.create!(
      kind: :sequence,
      title: "Anchor",
      intent: "g",
      position: 12,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    g_child = @project.sequences.create!(
      kind: :sequence,
      title: "Child anchor",
      intent: "b",
      position: 13,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => g.id }])

    child = @project.sequences.create!(
      kind: :thread,
      title: "Child",
      intent: "c",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => g_child.id }],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence: g,
      child_thread: child,
      child_order: 1
    )
    grandchild = thread_branch!("Grandchild", parent: child, anchor: g_child)

    groups = @genesis.reload.attach_branch_thread_menu_groups(anchor_sequence_id: g.id)
    assert_empty groups.direct_children, "child already on g"
    assert_equal [grandchild.id], groups.grandchildren.map(&:id)
    assert @genesis.attach_branch_thread_menu_enabled?(anchor_sequence_id: g.public_id)
  end

  test "attach_branch_thread_menu_groups lists orphans thread children in orphans_children tier" do
    orphans = @project.ensure_orphans_thread
    o_anchor = @project.sequences.create!(
      kind: :sequence,
      title: "Orphans anchor",
      intent: "o",
      position: 20,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    orphans.update!(steps_data: [{ "sequence_id" => o_anchor.id }])

    g = @project.sequences.create!(
      kind: :sequence,
      title: "Genesis anchor",
      intent: "g",
      position: 21,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "b",
      position: 22,
      steps_data: [{ "content" => "z" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => g.id }, { "sequence_id" => g2.id }])

    orphan_branch = @project.sequences.create!(
      kind: :thread,
      title: "Orphan branch",
      intent: "ob",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    ThreadNode.create!(
      parent_thread: orphans,
      parent_generative_sequence: o_anchor,
      child_thread: orphan_branch,
      child_order: 1
    )

    groups = @genesis.reload.attach_branch_thread_menu_groups(anchor_sequence_id: g2.id)
    assert_empty groups.direct_children
    assert_empty groups.grandchildren
    assert_equal [orphan_branch.id], groups.orphans_children.map(&:id)
    assert @genesis.attach_branch_thread_menu_enabled?(anchor_sequence_id: g2.id)
    assert @genesis.attach_branch_thread_menu_relevant?
  end

  test "attach_branch_thread_menu orphans_children empty when orphans thread has no branched children" do
    orphans = @project.ensure_orphans_thread
    o_anchor = @project.sequences.create!(
      kind: :sequence,
      title: "Orphans anchor",
      intent: "o",
      position: 23,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    orphans.update!(steps_data: [{ "sequence_id" => o_anchor.id }])

    g = @project.sequences.create!(
      kind: :sequence,
      title: "Genesis anchor",
      intent: "g",
      position: 24,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => g.id }])

    groups = @genesis.reload.attach_branch_thread_menu_groups(anchor_sequence_id: g.id)
    assert_empty groups.orphans_children
    assert_not @genesis.attach_branch_thread_menu_enabled?(anchor_sequence_id: g.id)
  end

  private

  def thread_branch!(title, parent:, anchor:)
    th = @project.sequences.create!(
      kind: :thread,
      title: title,
      intent: Sequence::THREAD_DEFAULT_INTENT,
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_genesis: false,
      is_orphans: false,
      is_term: false
    )
    ThreadNode.create!(
      parent_thread: parent,
      parent_generative_sequence: anchor,
      child_thread: th,
      child_order: 1
    )
    th
  end
end
