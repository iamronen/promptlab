# frozen_string_literal: true

require "test_helper"

class ProjectGenesisThreadTest < ActiveSupport::TestCase
  test "creates genesis and orphans root threads on project create" do
    project = Project.create!(name: "With weave", user: users(:alice))
    assert_equal 1, project.sequences.genesis_threads.count
    assert_equal 1, project.sequences.orphans_threads.count
    genesis = project.genesis_thread
    assert_predicate genesis, :thread?
    assert genesis.is_genesis
    assert_equal [], genesis.steps_data
    assert_equal Sequence::THREAD_DEFAULT_TITLE, genesis.title
    assert_equal project.user, genesis.created_by

    orphans = project.orphans_thread
    assert_predicate orphans, :thread?
    assert orphans.is_orphans
    assert_equal Sequence::ORPHANS_THREAD_TITLE, orphans.title
    assert_equal [], orphans.steps_data
  end

  test "ensure_orphans_thread returns existing orphans thread" do
    project = Project.create!(name: "Orphans idempotent", user: users(:alice))
    first = project.orphans_thread
    second = project.ensure_orphans_thread
    assert_equal first.id, second.id
    assert_equal 1, project.sequences.orphans_threads.count
  end

  test "genesis_thread finder returns genesis sequence" do
    project = Project.create!(name: "G", user: users(:alice))
    g = project.genesis_thread
    assert_kind_of Sequence, g
    assert_predicate g, :thread?
    assert g.is_genesis
  end

  test "bootstrap_initial_sequence_on_genesis! adds sequence to genesis strand" do
    project = Project.create!(name: "Bootstrap", user: users(:alice))
    assert_equal [], project.genesis_thread.steps_data

    seq = project.bootstrap_initial_sequence_on_genesis!
    assert_predicate seq, :sequence?
    assert_equal [[:sequence, seq.id]], project.genesis_thread.reload.strand_step_pairs
  end
end
