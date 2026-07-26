# frozen_string_literal: true

require "test_helper"

class ThreadStrandMutationsTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:alice)
    @project = Project.create!(name: "Weave project", user: users(:alice))
    @genesis = @project.genesis_thread
    @g = @project.sequences.create!(
      kind: :sequence,
      title: "G",
      intent: "g",
      position: 1,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    @t1 = @project.sequences.create!(
      kind: :bundle,
      title: "A",
      intent: "a",
      position: 1,
      steps_data: [{ "sequence_id" => @g.id }],
      is_term: false
    )
    @t2 = @project.sequences.create!(
      kind: :bundle,
      title: "B",
      intent: "b",
      position: 2,
      steps_data: [{ "sequence_id" => @g.id }],
      is_term: false
    )
    @genesis.update!(
      steps_data: [{ "bundle_id" => @t1.id }, { "bundle_id" => @t2.id }]
    )
  end

  test "thread_update_steps autosave returns no content" do
    patch thread_update_steps_project_sequence_path(@project, @genesis),
          params: {
            autosave: "1",
            strand_step_tokens: ["b:#{@t2.public_id}", "b:#{@t1.public_id}"]
          }
    assert_response :no_content
    assert_equal [@t2.id, @t1.id], @genesis.reload.thread_bundle_ids
  end

  test "thread_update_steps reorders strand bundles" do
    dest = open_project_path(@project)
    patch thread_update_steps_project_sequence_path(@project, @genesis),
          params: { bundle_ids: [@t2.public_id, @t1.public_id], redirect_to: dest }
    assert_redirected_to %r{\Ahttp://www.example.com#{Regexp.escape(dest)}}
    assert_equal [@t2.id, @t1.id], @genesis.reload.thread_bundle_ids
  end

  test "thread_insert_bundle appends a new bundle" do
    dest = open_project_path(@project)
    assert_difference -> { @project.sequences.bundles.count }, +1 do
      post thread_insert_bundle_project_sequence_path(@project, @genesis),
           params: { insert: "end", redirect_to: dest }
    end
    assert_redirected_to %r{focus_bundle_id=[A-Za-z0-9_-]+}
    bundle = Sequence.bundles.order(:id).last
    assert_equal @genesis.reload.thread_bundle_ids.last, bundle.id
  end

  test "thread_insert_sequence appends to strand end" do
    dest = open_project_path(@project)
    assert_difference -> { @project.sequences.generative_sequences.count }, +1 do
      post thread_insert_sequence_project_sequence_path(@project, @genesis),
           params: { insert: "end", redirect_to: dest }
    end
    assert_redirected_to %r{focus_transformation_id=[A-Za-z0-9_-]+}
    pairs = @genesis.reload.strand_step_pairs
    assert_equal :sequence, pairs.last[0]
  end

  test "thread_insert_sequence works when share is enabled but project disallows sharing" do
    @genesis.activate_share!(share_public_name: "Public Genesis")
    @project.update!(sharing_allowed: false)
    dest = open_project_path(@project)

    assert_difference -> { @project.sequences.generative_sequences.count }, +1 do
      post thread_insert_sequence_project_sequence_path(@project, @genesis),
           params: {
             autosave: "1",
             insert: "end",
             redirect_to: dest,
             weave_thread: @genesis.public_id
           },
           headers: { "Accept" => "application/json" }
    end
    assert_response :created
    assert_equal :sequence, @genesis.reload.strand_step_pairs.last[0]
    assert @genesis.share_state_enabled?
  end

  test "thread_insert_sequence inserts before a bundle step" do
    dest = open_project_path(@project)
    assert_difference -> { @project.sequences.generative_sequences.count }, +1 do
      post thread_insert_sequence_project_sequence_path(@project, @genesis),
           params: {
             insert: "before",
             relative_kind: "bundle",
             relative_to_id: @t1.public_id,
             redirect_to: dest
           }
    end
    assert_redirected_to %r{focus_transformation_id=[A-Za-z0-9_-]+}
    pairs = @genesis.reload.strand_step_pairs
    assert_equal :sequence, pairs[0][0]
    assert_equal @t1.id, pairs[1][1]
  end

  test "thread_insert_sequence autosave appends JSON with HTML fragments" do
    dest = open_project_path(@project)
    assert_difference -> { @project.sequences.generative_sequences.count }, +1 do
      post thread_insert_sequence_project_sequence_path(@project, @genesis),
           params: {
             autosave: "1",
             insert: "end",
             redirect_to: dest,
             weave_thread: @genesis.public_id
           },
           headers: { "Accept" => "application/json" }
    end
    assert_response :created
    body = response.parsed_body
    new_seq = @project.sequences.generative_sequences.order(:id).last
    assert_equal new_seq.public_id, body["sequence_public_id"]
    assert_equal "s:#{new_seq.public_id}", body["step_key"]
    assert_equal "end", body["insert_position"]
    assert body["index_row_html"].include?("data-strand-step=\"s:#{new_seq.public_id}\"")
    assert body["editor_child_html"].include?("thread_editor_sequence_#{new_seq.id}")
    assert_nil body["strand_shell_html"]
    assert_equal :sequence, @genesis.reload.strand_step_pairs.last[0]
  end

  test "thread_insert_sequence autosave before returns anchor and row index" do
    dest = open_project_path(@project)
    assert_difference -> { @project.sequences.generative_sequences.count }, +1 do
      post thread_insert_sequence_project_sequence_path(@project, @genesis),
           params: {
             autosave: "1",
             insert: "before",
             relative_kind: "bundle",
             relative_to_id: @t1.public_id,
             redirect_to: dest,
             weave_thread: @genesis.public_id
           },
           headers: { "Accept" => "application/json" }
    end
    assert_response :created
    body = response.parsed_body
    new_seq = @project.sequences.generative_sequences.order(:id).last
    assert_equal 0, body["row_index"]
    assert_equal "before", body["insert_position"]
    assert_equal "b:#{@t1.public_id}", body["anchor_step_key"]
    assert body["index_row_html"].include?("data-strand-step=\"s:#{new_seq.public_id}\"")
  end

  test "thread_insert_sequence autosave on empty strand returns strand shell html" do
    @genesis.update!(steps_data: [])
    dest = open_project_path(@project)
    assert_difference -> { @project.sequences.generative_sequences.count }, +1 do
      post thread_insert_sequence_project_sequence_path(@project, @genesis),
           params: {
             autosave: "1",
             insert: "end",
             redirect_to: dest,
             weave_thread: @genesis.public_id
           },
           headers: { "Accept" => "application/json" }
    end
    assert_response :created
    body = response.parsed_body
    new_seq = @project.sequences.generative_sequences.order(:id).last
    assert body["strand_shell_html"].present?
    assert body["strand_shell_html"].include?("data-thread-strand-panel-target=\"indexList\"")
    assert body["strand_shell_html"].include?("data-strand-step=\"s:#{new_seq.public_id}\"")
    assert_nil body["index_row_html"]
    assert_nil body["editor_child_html"]
  ensure
    @genesis.update!(steps_data: [{ "bundle_id" => @t1.id }, { "bundle_id" => @t2.id }])
  end

  test "thread_duplicate_strand_child_sequence duplicates sequence step and inserts after source on strand" do
    dest = open_project_path(@project)
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Solo",
      intent: "s",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "solo" }],
      is_term: false
    )
    @genesis.update!(
      steps_data: [
        { "bundle_id" => @t1.id },
        { "sequence_id" => solo.id }
      ]
    )

    assert_difference -> { @project.sequences.generative_sequences.count }, +1 do
      post thread_duplicate_strand_child_sequence_project_sequence_path(@project, @genesis),
           params: { source_sequence_id: solo.public_id, redirect_to: dest }
    end
    assert_response :redirect
    pairs = @genesis.reload.strand_step_pairs
    seq_ids = pairs.filter_map { |k, id| id if k == :sequence }
    assert_equal 2, seq_ids.size
    assert_equal solo.id, seq_ids[0]
    assert_operator seq_ids[1], :!=, solo.id
    copy = @project.sequences.generative_sequences.find(seq_ids[1])
    assert_match(/\(copy\)/i, copy.title.to_s)
  end

  test "thread_fork_strand creates child thread and thread node" do
    dest = open_project_path(@project)
    assert_difference -> { @project.sequences.threads.count }, +1 do
      assert_difference -> { @project.sequences.generative_sequences.count }, +1 do
        post thread_fork_strand_project_sequence_path(@project, @genesis),
             params: { parent_generative_sequence_id: @g.public_id, redirect_to: dest, thread_title: "My branch" }
      end
    end
    assert_response :redirect
    child = @project.sequences.threads.where(is_genesis: false, is_orphans: false).order(:id).last
    assert child
    assert_equal "My branch", child.title
    assert_equal @genesis.id, ThreadNode.find_by(child_thread: child).parent_thread_id
    seq_ids = child.steps_data.filter_map { |s| s["sequence_id"] }
    assert_equal 1, seq_ids.size
    new_seq = @project.sequences.generative_sequences.find(seq_ids.first)
    assert_equal Sequence::DEFAULT_TITLE, new_seq.title
    loc = response.headers["Location"]
    assert_match(/weave_thread=#{child.public_id}/, loc)
    assert_match(/open_threads=.*#{@genesis.public_id}.*#{child.public_id}|open_threads=.*#{child.public_id}.*#{@genesis.public_id}/, loc)
    assert_match(/focus_transformation_id=#{new_seq.public_id}/, loc)
    assert_no_match(/editor_mode=/, loc)
    assert_no_match(/thread_partner=/, loc)
  end

  test "thread_fork_strand creates child thread anchored on pipeline sequence inside bundle" do
    dest = open_project_path(@project)
    assert_difference -> { @project.sequences.threads.count }, +1 do
      post thread_fork_strand_project_sequence_path(@project, @genesis),
           params: { parent_generative_sequence_id: @g.public_id, redirect_to: dest, thread_title: "Pipeline branch" }
    end
    assert_response :redirect
    child = @project.sequences.threads.where(is_genesis: false, is_orphans: false).order(:id).last
    node = ThreadNode.find_by(child_thread: child)
    assert_equal "Pipeline branch", child.title
    assert_equal @genesis.id, node.parent_thread_id
    assert_equal @t1.id, node.parent_bundle_id
    assert_equal @g.id, node.parent_generative_sequence_id
  end

  test "thread_fork_strand rejects blank thread title" do
    dest = open_project_path(@project)
    assert_no_difference -> { @project.sequences.threads.count } do
      post thread_fork_strand_project_sequence_path(@project, @genesis),
           params: { parent_generative_sequence_id: @g.public_id, redirect_to: dest, thread_title: "   " }
    end
    assert_redirected_to dest
    assert_equal "Thread name is required.", flash[:alert]
  end

  test "thread_fork_strand twice from same generative sequence works" do
    dest = open_project_path(@project)
    post thread_fork_strand_project_sequence_path(@project, @genesis),
         params: { parent_generative_sequence_id: @g.public_id, redirect_to: dest, thread_title: "Branch one" }
    assert_response :redirect

    post thread_fork_strand_project_sequence_path(@project, @genesis),
         params: { parent_generative_sequence_id: @g.public_id, redirect_to: dest, thread_title: "Branch two" }
    assert_response :redirect

    nodes = ThreadNode.where(parent_thread_id: @genesis.id, parent_generative_sequence_id: @g.id).order(:child_order)
    assert_equal 2, nodes.size
    assert_equal [1, 2], nodes.pluck(:child_order)
    deps = SequenceDependency.where(parent_id: @genesis.id, kind: :thread_branch).order(:position)
    assert_equal 2, deps.size
    assert_equal [1, 2], deps.pluck(:position)
  end

  test "thread_unbundle_pipeline_sequence places first pipeline sequence before bundle on strand" do
    dest = open_project_path(@project)
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "g2",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    g3 = @project.sequences.create!(
      kind: :sequence,
      title: "G3",
      intent: "g3",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "z" }],
      is_term: false
    )
    @t1.update!(steps_data: [{ "sequence_id" => @g.id }, { "sequence_id" => g2.id }, { "sequence_id" => g3.id }])

    post thread_unbundle_pipeline_sequence_project_sequence_path(@project, @genesis),
         params: { bundle_id: @t1.public_id, sequence_id: @g.public_id, redirect_to: dest }

    assert_response :redirect
    pairs = @genesis.reload.strand_step_pairs
    assert_equal [:sequence, @g.id], pairs[0]
    assert_equal [:bundle, @t1.id], pairs[1]
    assert_equal [g2.id, g3.id], @t1.reload.pipeline_generative_sequence_ids
  end

  test "thread_unbundle_pipeline_sequence places non-first pipeline sequence after bundle on strand" do
    dest = open_project_path(@project)
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "g2",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    g3 = @project.sequences.create!(
      kind: :sequence,
      title: "G3",
      intent: "g3",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "z" }],
      is_term: false
    )
    @t1.update!(steps_data: [{ "sequence_id" => @g.id }, { "sequence_id" => g2.id }, { "sequence_id" => g3.id }])

    post thread_unbundle_pipeline_sequence_project_sequence_path(@project, @genesis),
         params: { bundle_id: @t1.public_id, sequence_id: g2.public_id, redirect_to: dest }

    assert_response :redirect
    pairs = @genesis.reload.strand_step_pairs
    assert_equal [:bundle, @t1.id], pairs[0]
    assert_equal [:sequence, g2.id], pairs[1]
    assert_equal [@g.id, g3.id], @t1.reload.pipeline_generative_sequence_ids
  end

  test "thread_unbundle_pipeline_sequence dissolves bundle when one sequence remains" do
    dest = open_project_path(@project)
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "g2",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @t1.update!(steps_data: [{ "sequence_id" => @g.id }, { "sequence_id" => g2.id }])
    bundle_id = @t1.id
    @genesis.update!(steps_data: [{ "bundle_id" => bundle_id }])

    post thread_unbundle_pipeline_sequence_project_sequence_path(@project, @genesis),
         params: { bundle_id: @t1.public_id, sequence_id: @g.public_id, redirect_to: dest }

    assert_response :redirect
    assert_nil @project.sequences.bundles.find_by(id: bundle_id)
    pairs = @genesis.reload.strand_step_pairs
    assert_equal [[:sequence, @g.id], [:sequence, g2.id]], pairs
  end

  test "thread_unbundle_pipeline_sequence removes lone bundle when unbundling only child" do
    dest = open_project_path(@project)
    @genesis.update!(steps_data: [{ "bundle_id" => @t1.id }])
    bundle_id = @t1.id

    post thread_unbundle_pipeline_sequence_project_sequence_path(@project, @genesis),
         params: { bundle_id: @t1.public_id, sequence_id: @g.public_id, redirect_to: dest }

    assert_response :redirect
    assert_nil @project.sequences.bundles.find_by(id: bundle_id)
    assert_equal [[:sequence, @g.id]], @genesis.reload.strand_step_pairs
  end

  test "thread_unbundle_pipeline_sequence redirects to workspace when bundle editor was open" do
    @genesis.update!(steps_data: [{ "bundle_id" => @t1.id }])
    bundle_id = @t1.id
    dest = edit_project_bundle_path(@project, @t1, weave_thread: @genesis.public_id, workspace_mode: "fabric")

    post thread_unbundle_pipeline_sequence_project_sequence_path(@project, @genesis),
         params: {
           bundle_id: @t1.public_id,
           sequence_id: @g.public_id,
           redirect_to: dest,
           weave_thread: @genesis.public_id,
           workspace_mode: "fabric"
         }

    assert_response :redirect
    assert_nil @project.sequences.bundles.find_by(id: bundle_id)
    loc = @response.redirect_url
    assert_match(%r{/projects/#{@project.public_id}/open}, loc)
    refute_match(%r{/bundles/#{@t1.public_id}/edit}, loc)
    assert_match(/focus_transformation_id=#{@g.public_id}/, loc)
    refute_match(/focus_bundle_id=#{@t1.public_id}/, loc)
  end

  test "thread_unbundle_pipeline_sequence nullifies parent_bundle_id on thread nodes when bundle destroyed" do
    dest = open_project_path(@project)
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "g2",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @t1.update!(steps_data: [{ "sequence_id" => @g.id }, { "sequence_id" => g2.id }])
    @genesis.update!(steps_data: [{ "bundle_id" => @t1.id }])

    next_thread_pos = @project.sequences.threads.maximum(:position).to_i + 1
    child_thread = @project.sequences.create!(
      kind: :thread,
      title: "Fork",
      intent: "f",
      position: next_thread_pos,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    node = ThreadNode.create!(
      parent_thread: @genesis,
      parent_bundle: @t1,
      parent_generative_sequence: @g,
      child_thread: child_thread,
      child_order: 1
    )
    bundle_id = @t1.id

    post thread_unbundle_pipeline_sequence_project_sequence_path(@project, @genesis),
         params: { bundle_id: @t1.public_id, sequence_id: @g.public_id, redirect_to: dest }

    assert_response :redirect
    assert_nil @project.sequences.bundles.find_by(id: bundle_id)
    assert_nil node.reload.parent_bundle_id
    assert_equal child_thread.id, @project.sequences.threads.find(child_thread.id).id
  end

  test "thread_unbundle_pipeline_sequence autosave returns no content" do
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "g2",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    g3 = @project.sequences.create!(
      kind: :sequence,
      title: "G3",
      intent: "g3",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "z" }],
      is_term: false
    )
    @t1.update!(steps_data: [{ "sequence_id" => @g.id }, { "sequence_id" => g2.id }, { "sequence_id" => g3.id }])

    post thread_unbundle_pipeline_sequence_project_sequence_path(@project, @genesis),
         params: { bundle_id: @t1.public_id, sequence_id: @g.public_id, autosave: "1" }

    assert_response :no_content
  end

  test "thread_merge_adjacent_strand_steps merges two sequences into a new bundle" do
    dest = open_project_path(@project)
    h1 = @project.sequences.create!(
      kind: :sequence,
      title: "H1",
      intent: "h1",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "a" }],
      is_term: false
    )
    h2 = @project.sequences.create!(
      kind: :sequence,
      title: "H2",
      intent: "h2",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "b" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => h1.id }, { "sequence_id" => h2.id }])

    assert_difference -> { @project.sequences.bundles.count }, +1 do
      post thread_merge_adjacent_strand_steps_project_sequence_path(@project, @genesis),
           params: {
             strand_step_token: "s:#{h2.public_id}",
             merge_direction: "previous",
             redirect_to: dest
           }
    end
    assert_response :redirect
    pairs = @genesis.reload.strand_step_pairs
    assert_equal 1, pairs.size
    assert_equal :bundle, pairs[0][0]
    bundle = @project.sequences.bundles.find(pairs[0][1])
    assert_equal [h1.id, h2.id], bundle.pipeline_generative_sequence_ids
  end

  test "thread_merge_adjacent_strand_steps merge next joins sequences in thread order" do
    dest = open_project_path(@project)
    h1 = @project.sequences.create!(
      kind: :sequence,
      title: "H1",
      intent: "h1",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "a" }],
      is_term: false
    )
    h2 = @project.sequences.create!(
      kind: :sequence,
      title: "H2",
      intent: "h2",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "b" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => h1.id }, { "sequence_id" => h2.id }])

    post thread_merge_adjacent_strand_steps_project_sequence_path(@project, @genesis),
         params: {
           strand_step_token: "s:#{h1.public_id}",
           merge_direction: "next",
           redirect_to: dest
         }
    assert_response :redirect
    pairs = @genesis.reload.strand_step_pairs
    assert_equal 1, pairs.size
    bundle = @project.sequences.bundles.find(pairs[0][1])
    assert_equal [h1.id, h2.id], bundle.pipeline_generative_sequence_ids
  end

  test "thread_merge_adjacent_strand_steps prepends loose sequence to bundle below" do
    dest = open_project_path(@project)
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Solo",
      intent: "s",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "solo" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => solo.id }, { "bundle_id" => @t1.id }])

    assert_no_difference -> { @project.sequences.bundles.count } do
      post thread_merge_adjacent_strand_steps_project_sequence_path(@project, @genesis),
           params: {
             strand_step_token: "s:#{solo.public_id}",
             merge_direction: "next",
             redirect_to: dest
           }
    end
    assert_response :redirect
    assert_equal [[:bundle, @t1.id]], @genesis.reload.strand_step_pairs
    assert_equal [solo.id, @g.id], @t1.reload.pipeline_generative_sequence_ids
  end

  test "thread_merge_adjacent_strand_steps appends loose sequence after bundle" do
    dest = open_project_path(@project)
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Solo",
      intent: "s",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "solo" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "bundle_id" => @t1.id }, { "sequence_id" => solo.id }])

    post thread_merge_adjacent_strand_steps_project_sequence_path(@project, @genesis),
         params: {
           strand_step_token: "b:#{@t1.public_id}",
           merge_direction: "next",
           redirect_to: dest
         }
    assert_response :redirect
    assert_equal [[:bundle, @t1.id]], @genesis.reload.strand_step_pairs
    assert_equal [@g.id, solo.id], @t1.reload.pipeline_generative_sequence_ids
  end

  test "thread_merge_adjacent_strand_steps merges two bundles into one" do
    dest = open_project_path(@project)
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "g2",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @t2.update!(steps_data: [{ "sequence_id" => g2.id }])
    @genesis.update!(steps_data: [{ "bundle_id" => @t1.id }, { "bundle_id" => @t2.id }])
    absorbed_id = @t2.id

    assert_difference -> { @project.sequences.bundles.count }, -1 do
      post thread_merge_adjacent_strand_steps_project_sequence_path(@project, @genesis),
           params: {
             strand_step_token: "b:#{@t2.public_id}",
             merge_direction: "previous",
             redirect_to: dest
           }
    end
    assert_response :redirect
    assert_nil @project.sequences.bundles.find_by(id: absorbed_id)
    assert_equal [[:bundle, @t1.id]], @genesis.reload.strand_step_pairs
    assert_equal [@g.id, g2.id], @t1.reload.pipeline_generative_sequence_ids
  end

  test "thread_merge_adjacent_strand_steps reparents thread nodes from absorbed bundle" do
    dest = open_project_path(@project)
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "g2",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @t2.update!(steps_data: [{ "sequence_id" => g2.id }])
    @genesis.update!(steps_data: [{ "bundle_id" => @t1.id }, { "bundle_id" => @t2.id }])

    next_thread_pos = @project.sequences.threads.maximum(:position).to_i + 1
    child_thread = @project.sequences.create!(
      kind: :thread,
      title: "Fork2",
      intent: "f",
      position: next_thread_pos,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    node = ThreadNode.create!(
      parent_thread: @genesis,
      parent_bundle: @t2,
      parent_generative_sequence: g2,
      child_thread: child_thread,
      child_order: 1
    )

    post thread_merge_adjacent_strand_steps_project_sequence_path(@project, @genesis),
         params: {
           strand_step_token: "b:#{@t2.public_id}",
           merge_direction: "previous",
           redirect_to: dest
         }
    assert_response :redirect
    assert_equal @t1.id, node.reload.parent_bundle_id
  end

  test "thread_merge_adjacent_strand_steps rejects merge previous on first row" do
    dest = open_project_path(@project)
    @genesis.update!(steps_data: [{ "sequence_id" => @g.id }, { "bundle_id" => @t1.id }])
    post thread_merge_adjacent_strand_steps_project_sequence_path(@project, @genesis),
         params: {
           strand_step_token: "s:#{@g.public_id}",
           merge_direction: "previous",
           redirect_to: dest
         }
    assert_response :redirect
    assert_equal [[:sequence, @g.id], [:bundle, @t1.id]], @genesis.reload.strand_step_pairs
  end

  test "thread_merge_adjacent_strand_steps rejects merge next on last row" do
    dest = open_project_path(@project)
    @genesis.update!(steps_data: [{ "sequence_id" => @g.id }, { "bundle_id" => @t1.id }])
    post thread_merge_adjacent_strand_steps_project_sequence_path(@project, @genesis),
         params: {
           strand_step_token: "b:#{@t1.public_id}",
           merge_direction: "next",
           redirect_to: dest
         }
    assert_response :redirect
    assert_equal [[:sequence, @g.id], [:bundle, @t1.id]], @genesis.reload.strand_step_pairs
  end

  test "thread_merge_adjacent_strand_steps autosave returns no content" do
    h1 = @project.sequences.create!(
      kind: :sequence,
      title: "H1",
      intent: "h1",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "a" }],
      is_term: false
    )
    h2 = @project.sequences.create!(
      kind: :sequence,
      title: "H2",
      intent: "h2",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "b" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => h1.id }, { "sequence_id" => h2.id }])

    post thread_merge_adjacent_strand_steps_project_sequence_path(@project, @genesis),
         params: {
           strand_step_token: "s:#{h2.public_id}",
           merge_direction: "previous",
           autosave: "1"
         }
    assert_response :no_content
    assert_equal 1, @genesis.reload.strand_step_pairs.size
    assert_equal :bundle, @genesis.strand_step_pairs.first[0]
  end

  test "thread_dissolve_strand_bundle expands bundle to sequences at strand position" do
    dest = open_project_path(@project)
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "g2",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @t1.update!(steps_data: [{ "sequence_id" => @g.id }, { "sequence_id" => g2.id }])
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Before",
      intent: "b",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "b" }],
      is_term: false
    )
    after = @project.sequences.create!(
      kind: :sequence,
      title: "After",
      intent: "a",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "a" }],
      is_term: false
    )
    @genesis.update!(
      steps_data: [
        { "sequence_id" => solo.id },
        { "bundle_id" => @t1.id },
        { "sequence_id" => after.id }
      ]
    )
    bundle_id = @t1.id

    assert_difference -> { @project.sequences.bundles.count }, -1 do
      post thread_dissolve_strand_bundle_project_sequence_path(@project, @genesis),
           params: { bundle_id: @t1.public_id, redirect_to: dest }
    end
    assert_response :redirect
    assert_nil @project.sequences.bundles.find_by(id: bundle_id)
    pairs = @genesis.reload.strand_step_pairs
    assert_equal(
      [
        [:sequence, solo.id],
        [:sequence, @g.id],
        [:sequence, g2.id],
        [:sequence, after.id]
      ],
      pairs
    )
  end

  test "thread_dissolve_strand_bundle removes empty bundle step from strand" do
    dest = open_project_path(@project)
    @t1.update!(steps_data: [])
    @genesis.update!(steps_data: [{ "bundle_id" => @t1.id }])
    bundle_id = @t1.id

    assert_difference -> { @project.sequences.bundles.count }, -1 do
      post thread_dissolve_strand_bundle_project_sequence_path(@project, @genesis),
           params: { bundle_id: @t1.public_id, redirect_to: dest }
    end
    assert_response :redirect
    assert_empty @genesis.reload.strand_step_pairs
  end

  test "thread_dissolve_strand_bundle rejects bundle not on strand" do
    dest = open_project_path(@project)
    lone = @project.sequences.create!(
      kind: :bundle,
      title: "Lonely",
      intent: "l",
      position: @project.sequences.bundles.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false
    )

    post thread_dissolve_strand_bundle_project_sequence_path(@project, @genesis),
         params: { bundle_id: lone.public_id, redirect_to: dest }
    assert_response :redirect
    assert lone.reload
    assert_includes @genesis.reload.strand_step_pairs, [:bundle, @t1.id]
  end

  test "thread_dissolve_strand_bundle autosave returns no content" do
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "g2",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @t1.update!(steps_data: [{ "sequence_id" => @g.id }, { "sequence_id" => g2.id }])
    @genesis.update!(steps_data: [{ "bundle_id" => @t1.id }])

    post thread_dissolve_strand_bundle_project_sequence_path(@project, @genesis),
         params: { bundle_id: @t1.public_id, autosave: "1" }
    assert_response :no_content
    assert_nil @project.sequences.bundles.find_by(id: @t1.id)
    pairs = @genesis.reload.strand_step_pairs
    assert_equal 2, pairs.size
    assert_equal [:sequence, @g.id], pairs[0]
    assert_equal [:sequence, g2.id], pairs[1]
  end

  test "sequences update autosave renames a branch thread title" do
    dest = open_project_path(@project)
    assert_difference -> { @project.sequences.threads.count }, +1 do
      post thread_fork_strand_project_sequence_path(@project, @genesis),
           params: { parent_generative_sequence_id: @g.public_id, redirect_to: dest, thread_title: "Fork for rename test" }
    end
    child = @project.sequences.threads.where(is_genesis: false, is_orphans: false).order(:id).last

    patch project_sequence_path(@project, child),
          params: { autosave: "1", sequence: { title: "Renamed strand  " } },
          headers: { "Accept" => "application/json" }

    assert_response :ok
    body = JSON.parse(response.body)
    assert_equal "Renamed strand", body["title"]
    assert_equal "Renamed strand", child.reload.title
  end

  test "thread_fork_strand trims trailing whitespace from thread title" do
    dest = open_project_path(@project)
    assert_difference -> { @project.sequences.threads.count }, +1 do
      post thread_fork_strand_project_sequence_path(@project, @genesis),
           params: { parent_generative_sequence_id: @g.public_id, redirect_to: dest, thread_title: "Fork name  " }
    end
    child = @project.sequences.threads.where(is_genesis: false, is_orphans: false).order(:id).last
    assert_equal "Fork name", child.title
  end

  test "sequences update rejects genesis thread title change via autosave" do
    patch project_sequence_path(@project, @genesis),
          params: { autosave: "1", sequence: { title: "Renamed genesis" } },
          headers: { "Accept" => "application/json" }

    assert_response :unprocessable_entity
    assert_predicate @genesis.reload.title, :present?
    assert_not_equal "Renamed genesis", @genesis.title
  end

  test "sequences update does not accept bundles through sequences route" do
    patch project_sequence_path(@project, @t1),
          params: { autosave: "1", sequence: { title: "Hack" } },
          headers: { "Accept" => "application/json" }

    assert_response :not_found
  end

  test "thread_move_sequence_to_thread moves direct strand sequence to end of target" do
    dest = open_project_path(@project)
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Solo",
      intent: "s",
      position: 99,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    @genesis.update!(
      steps_data: [
        { "sequence_id" => solo.id },
        { "bundle_id" => @t1.id },
        { "bundle_id" => @t2.id }
      ]
    )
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
      parent_thread: @genesis,
      parent_generative_sequence_id: @g.id,
      child_thread: other,
      child_order: 1
    )

    post thread_move_sequence_to_thread_project_sequence_path(@project, @genesis),
         params: {
           sequence_id: solo.public_id,
           target_thread_id: other.public_id,
           redirect_to: dest,
           weave_thread: @genesis.public_id,
           open_threads: "#{@genesis.public_id}"#{@genesis.public_id},#{other.public_id}"
         }

    assert_response :redirect
    assert_match(/weave_thread=#{other.public_id}/, @response.redirect_url)
    assert_match(/focus_transformation_id=#{solo.public_id}/, @response.redirect_url)
    refute_includes @genesis.reload.strand_step_pairs, [:sequence, solo.id]
    assert_equal [:sequence, solo.id], other.reload.strand_step_pairs.last
  end

  test "thread_move_sequence_to_thread moves sequence from bundle to target strand" do
    dest = open_project_path(@project)
    g_only = @project.sequences.create!(
      kind: :sequence,
      title: "OnlyInBundle",
      intent: "x",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "z" }],
      is_term: false
    )
    bundle_only = @project.sequences.create!(
      kind: :bundle,
      title: "SingleSeqBundle",
      intent: "b",
      position: @project.sequences.bundles.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => g_only.id }],
      is_term: false
    )
    anchor_only = @project.sequences.create!(
      kind: :sequence,
      title: "AnchorForBranch",
      intent: "x",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "a" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "bundle_id" => bundle_only.id }, { "sequence_id" => anchor_only.id }])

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
      parent_thread: @genesis,
      parent_generative_sequence_id: anchor_only.id,
      child_thread: other,
      child_order: 1
    )

    post thread_move_sequence_to_thread_project_sequence_path(@project, @genesis),
         params: {
           sequence_id: g_only.public_id,
           target_thread_id: other.public_id,
           from_bundle_id: bundle_only.public_id,
           redirect_to: dest,
           weave_thread: @genesis.public_id
         }

    assert_response :redirect
    assert_nil flash[:alert], flash.to_hash.inspect
    assert_equal "Sequence moved to thread.", flash[:notice]
    assert_equal [[:sequence, anchor_only.id]], @genesis.reload.strand_step_pairs
    assert_equal [:sequence, g_only.id], other.reload.strand_step_pairs.last
  end

  test "thread_move_sequence_to_thread rejects moving to same thread" do
    dest = open_project_path(@project)
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Solo",
      intent: "s",
      position: 99,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => solo.id }])

    post thread_move_sequence_to_thread_project_sequence_path(@project, @genesis),
         params: {
           sequence_id: solo.public_id,
           target_thread_id: @genesis.public_id,
           redirect_to: dest
         }

    assert_response :redirect
    assert_match(/example\.com#{Regexp.escape(dest)}/, @response.redirect_url)
    assert_includes flash[:alert].to_s.downcase, "invalid"
  end

  test "thread_move_sequence_to_thread rejects moving into thread branched from that sequence" do
    dest = open_project_path(@project)
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Solo",
      intent: "s",
      position: 99,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => solo.id }])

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
      parent_thread: @genesis,
      parent_generative_sequence_id: solo.id,
      child_thread: other,
      child_order: 1
    )

    post thread_move_sequence_to_thread_project_sequence_path(@project, @genesis),
         params: {
           sequence_id: solo.public_id,
           target_thread_id: other.public_id,
           redirect_to: dest,
           weave_thread: @genesis.public_id
         }

    assert_response :redirect
    assert_match(/example\.com#{Regexp.escape(dest)}/, @response.redirect_url)
    assert_includes flash[:alert].to_s, "branched from that sequence"
    assert_equal [[:sequence, solo.id]], @genesis.reload.strand_step_pairs
    assert_empty other.reload.strand_step_pairs
  end

  test "thread_move_sequence_to_thread migrates branch threads to target" do
    dest = open_project_path(@project)
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Solo",
      intent: "s",
      position: 99,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    @genesis.update!(
      steps_data: [{ "sequence_id" => solo.id }, { "bundle_id" => @t1.id }]
    )

    branch = @project.sequences.create!(
      kind: :thread,
      title: "Branch",
      intent: "b",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => @g.id }],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    branch_node = ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence_id: solo.id,
      child_thread: branch,
      child_order: 1
    )

    target = @project.sequences.create!(
      kind: :thread,
      title: "Target",
      intent: "t",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence_id: @g.id,
      child_thread: target,
      child_order: 1
    )

    post thread_move_sequence_to_thread_project_sequence_path(@project, @genesis),
         params: {
           sequence_id: solo.public_id,
           target_thread_id: target.public_id,
           redirect_to: dest,
           weave_thread: @genesis.public_id
         }

    assert_response :redirect
    assert_nil flash[:alert], flash.to_hash.inspect
    assert_equal "Sequence moved to thread.", flash[:notice]
    assert_equal [[:bundle, @t1.id]], @genesis.reload.strand_step_pairs
    assert_equal [[:sequence, solo.id]], target.reload.strand_step_pairs

    branch_node.reload
    assert_equal target.id, branch_node.parent_thread_id
    assert_equal solo.id, branch_node.parent_generative_sequence_id
    assert_equal branch.id, branch_node.child_thread_id
    assert_nil branch_node.parent_bundle_id
    assert_equal [[:sequence, @g.id]], branch.reload.strand_step_pairs
    assert SequenceDependency.exists?(
      parent_id: target.id,
      child_id: branch.id,
      kind: :thread_branch,
      anchor_sequence_id: solo.id
    )
  end

  test "thread_move_bundle_to_thread appends bundle to end of target strand" do
    dest = open_project_path(@project)
    anchor = @project.sequences.create!(
      kind: :sequence,
      title: "Anchor",
      intent: "a",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    @genesis.update!(
      steps_data: [
        { "bundle_id" => @t1.id },
        { "bundle_id" => @t2.id },
        { "sequence_id" => anchor.id }
      ]
    )
    other = @project.sequences.create!(
      kind: :thread,
      title: "Dest",
      intent: "d",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence_id: anchor.id,
      child_thread: other,
      child_order: 1
    )

    post thread_move_bundle_to_thread_project_sequence_path(@project, @genesis),
         params: {
           bundle_id: @t1.public_id,
           target_thread_id: other.public_id,
           redirect_to: dest,
           weave_thread: @genesis.public_id
         }

    assert_response :redirect
    assert_equal "Bundle moved to thread.", flash[:notice]
    assert_equal [[:bundle, @t2.id], [:sequence, anchor.id]], @genesis.reload.strand_step_pairs
    assert_equal [[:bundle, @t1.id]], other.reload.strand_step_pairs
    assert_match(/focus_bundle_id=#{@t1.public_id}/, @response.redirect_url)
    assert_match(/weave_thread=#{other.public_id}/, @response.redirect_url)
  end

  test "thread_move_bundle_to_thread migrates branch threads for pipeline sequences" do
    dest = open_project_path(@project)
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Pipe",
      intent: "p",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    bundle_only = @project.sequences.create!(
      kind: :bundle,
      title: "Pipeline bundle",
      intent: "b",
      position: @project.sequences.bundles.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => solo.id }],
      is_term: false
    )
    strand_anchor = @project.sequences.create!(
      kind: :sequence,
      title: "Strand anchor",
      intent: "a",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    @genesis.update!(
      steps_data: [{ "bundle_id" => bundle_only.id }, { "sequence_id" => strand_anchor.id }]
    )

    branch = @project.sequences.create!(
      kind: :thread,
      title: "Branch",
      intent: "b",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => @g.id }],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    branch_node = ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence_id: solo.id,
      child_thread: branch,
      child_order: 1
    )

    target = @project.sequences.create!(
      kind: :thread,
      title: "Target",
      intent: "t",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence_id: strand_anchor.id,
      child_thread: target,
      child_order: 1
    )

    post thread_move_bundle_to_thread_project_sequence_path(@project, @genesis),
         params: {
           bundle_id: bundle_only.public_id,
           target_thread_id: target.public_id,
           redirect_to: dest,
           weave_thread: @genesis.public_id
         }

    assert_response :redirect
    assert_nil flash[:alert], flash.to_hash.inspect
    assert_equal "Bundle moved to thread.", flash[:notice]
    assert_equal [[:sequence, strand_anchor.id]], @genesis.reload.strand_step_pairs
    assert_equal [[:bundle, bundle_only.id]], target.reload.strand_step_pairs

    branch_node.reload
    assert_equal target.id, branch_node.parent_thread_id
    assert_equal solo.id, branch_node.parent_generative_sequence_id
    assert_equal bundle_only.id, branch_node.parent_bundle_id
    assert_equal branch.id, branch_node.child_thread_id
    assert_equal [[:sequence, @g.id]], branch.reload.strand_step_pairs
    assert SequenceDependency.exists?(
      parent_id: target.id,
      child_id: branch.id,
      kind: :thread_branch,
      anchor_sequence_id: solo.id
    )
  end

  test "thread_move_bundle_to_thread rejects moving to same thread" do
    dest = open_project_path(@project)
    post thread_move_bundle_to_thread_project_sequence_path(@project, @genesis),
         params: {
           bundle_id: @t1.public_id,
           target_thread_id: @genesis.public_id,
           redirect_to: dest
         }

    assert_response :redirect
    assert_includes flash[:alert].to_s.downcase, "invalid"
    assert_equal [[:bundle, @t1.id], [:bundle, @t2.id]], @genesis.reload.strand_step_pairs
  end

  test "thread_move_bundle_to_thread rejects moving into thread branched from pipeline sequence" do
    dest = open_project_path(@project)
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Pipe",
      intent: "p",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    bundle_only = @project.sequences.create!(
      kind: :bundle,
      title: "Pipeline bundle",
      intent: "b",
      position: @project.sequences.bundles.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => solo.id }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "bundle_id" => bundle_only.id }])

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
      parent_thread: @genesis,
      parent_generative_sequence_id: solo.id,
      child_thread: other,
      child_order: 1
    )

    post thread_move_bundle_to_thread_project_sequence_path(@project, @genesis),
         params: {
           bundle_id: bundle_only.public_id,
           target_thread_id: other.public_id,
           redirect_to: dest
         }

    assert_response :redirect
    assert_includes flash[:alert].to_s, "branched from a sequence in that bundle"
    assert_equal [[:bundle, bundle_only.id]], @genesis.reload.strand_step_pairs
    assert_empty other.reload.strand_step_pairs
  end

  test "thread_move_bundle_to_thread rejects when target strand already includes a pipeline sequence" do
    dest = open_project_path(@project)
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Dup",
      intent: "d",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    strand_anchor = @project.sequences.create!(
      kind: :sequence,
      title: "StrandAnchor",
      intent: "x",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    bundle_moving = @project.sequences.create!(
      kind: :bundle,
      title: "WillMove",
      intent: "b",
      position: @project.sequences.bundles.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => solo.id }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "bundle_id" => bundle_moving.id }, { "sequence_id" => strand_anchor.id }])

    other = @project.sequences.create!(
      kind: :thread,
      title: "HasSolo",
      intent: "o",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => solo.id }],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence_id: strand_anchor.id,
      child_thread: other,
      child_order: 1
    )

    post thread_move_bundle_to_thread_project_sequence_path(@project, @genesis),
         params: {
           bundle_id: bundle_moving.public_id,
           target_thread_id: other.public_id,
           redirect_to: dest
         }

    assert_response :redirect
    assert_includes flash[:alert].to_s, "already on the target strand"
    assert_equal [[:bundle, bundle_moving.id], [:sequence, strand_anchor.id]], @genesis.reload.strand_step_pairs
    assert_equal [[:sequence, solo.id]], other.reload.strand_step_pairs
  end

  test "thread_attach_branch_thread reanchors within same parent thread" do
    dest = open_project_path(@project)
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "x",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @genesis.update!(
      steps_data: [{ "sequence_id" => @g.id }, { "sequence_id" => g2.id }]
    )
    branch = @project.sequences.create!(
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
      parent_thread: @genesis,
      parent_generative_sequence: @g,
      child_thread: branch,
      child_order: 1
    )

    post thread_attach_branch_thread_project_sequence_path(@project, @genesis),
         params: {
           child_thread_id: branch.public_id,
           anchor_sequence_id: g2.public_id,
           redirect_to: dest
         }

    assert_response :redirect
    assert_equal "Thread branch attached.", flash[:notice]
    node = ThreadNode.find_by(child_thread_id: branch.id)
    assert_equal @genesis.id, node.parent_thread_id
    assert_equal g2.id, node.parent_generative_sequence_id
    assert_nil node.parent_bundle_id
  end

  test "thread_attach_branch_thread reanchors grandchild onto genesis strand" do
    dest = open_project_path(@project)
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "x",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    g_child = @project.sequences.create!(
      kind: :sequence,
      title: "Child anchor",
      intent: "c",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "z" }],
      is_term: false
    )
    @genesis.update!(
      steps_data: [{ "sequence_id" => @g.id }, { "sequence_id" => g2.id }]
    )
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
      parent_generative_sequence: @g,
      child_thread: child,
      child_order: 1
    )
    grandchild = @project.sequences.create!(
      kind: :thread,
      title: "Grandchild",
      intent: "gc",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    ThreadNode.create!(
      parent_thread: child,
      parent_generative_sequence: g_child,
      child_thread: grandchild,
      child_order: 1
    )

    post thread_attach_branch_thread_project_sequence_path(@project, @genesis),
         params: {
           child_thread_id: grandchild.public_id,
           anchor_sequence_id: g2.public_id,
           redirect_to: dest
         }

    assert_response :redirect
    assert_equal "Thread branch attached.", flash[:notice]
    node = ThreadNode.find_by(child_thread_id: grandchild.id)
    assert_equal @genesis.id, node.parent_thread_id
    assert_equal g2.id, node.parent_generative_sequence_id
    assert_nil node.parent_bundle_id
  end

  test "thread_attach_branch_thread reanchors thread from orphans strand onto genesis" do
    dest = open_project_path(@project)
    orphans = @project.ensure_orphans_thread
    o_anchor = @project.sequences.create!(
      kind: :sequence,
      title: "Orphans anchor",
      intent: "o",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    orphans.update!(steps_data: [{ "sequence_id" => o_anchor.id }])

    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "x",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @genesis.update!(
      steps_data: [{ "sequence_id" => @g.id }, { "sequence_id" => g2.id }]
    )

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

    post thread_attach_branch_thread_project_sequence_path(@project, @genesis),
         params: {
           child_thread_id: orphan_branch.public_id,
           anchor_sequence_id: g2.public_id,
           redirect_to: dest
         }

    assert_response :redirect
    assert_equal "Thread branch attached.", flash[:notice]
    node = ThreadNode.find_by(child_thread_id: orphan_branch.id)
    assert_equal @genesis.id, node.parent_thread_id
    assert_equal g2.id, node.parent_generative_sequence_id
    assert_nil node.parent_bundle_id
  end

  test "thread_attach_branch_thread moves branch to another parent thread and resyncs deps" do
    dest = open_project_path(@project)
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "G2",
      intent: "x",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    @genesis.update!(
      steps_data: [{ "sequence_id" => @g.id }, { "sequence_id" => g2.id }]
    )
    branch_a = @project.sequences.create!(
      kind: :thread,
      title: "Branch A",
      intent: "a",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    branch_b = @project.sequences.create!(
      kind: :thread,
      title: "Branch B",
      intent: "b",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence: @g,
      child_thread: branch_a,
      child_order: 1
    )
    ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence: g2,
      child_thread: branch_b,
      child_order: 1
    )
    h = @project.sequences.create!(
      kind: :sequence,
      title: "H",
      intent: "h",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "h" }],
      is_term: false
    )
    branch_b.update!(steps_data: [{ "sequence_id" => h.id }])

    post thread_attach_branch_thread_project_sequence_path(@project, branch_b),
         params: {
           child_thread_id: branch_a.public_id,
           anchor_sequence_id: h.public_id,
           redirect_to: dest,
           open_threads: "#{@genesis.public_id}"#{@genesis.public_id},#{branch_a.public_id},#{branch_b.public_id}"
         }

    assert_response :redirect
    node = ThreadNode.find_by(child_thread_id: branch_a.id)
    assert_equal branch_b.id, node.parent_thread_id
    assert_equal h.id, node.parent_generative_sequence_id

    genesis_branch_ids =
      SequenceDependency.where(parent_id: @genesis.id, kind: :thread_branch).order(:position).pluck(:child_id)
    assert_equal [branch_b.id], genesis_branch_ids

    b_branch_ids =
      SequenceDependency.where(parent_id: branch_b.id, kind: :thread_branch).pluck(:child_id)
    assert_equal [branch_a.id], b_branch_ids
  end

  test "thread_attach_branch_thread updates bundle anchor" do
    dest = open_project_path(@project)
    g1 = @project.sequences.create!(
      kind: :sequence,
      title: "GP1",
      intent: "p",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "p" }],
      is_term: false
    )
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "GP2",
      intent: "q",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "q" }],
      is_term: false
    )
    b1 = @project.sequences.create!(
      kind: :bundle,
      title: "Pipe1",
      intent: "b",
      position: @project.sequences.bundles.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => g1.id }],
      is_term: false
    )
    b2 = @project.sequences.create!(
      kind: :bundle,
      title: "Pipe2",
      intent: "b",
      position: @project.sequences.bundles.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => g2.id }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "bundle_id" => b1.id }, { "bundle_id" => b2.id }])

    branch = @project.sequences.create!(
      kind: :thread,
      title: "FromPipe1",
      intent: "x",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    ThreadNode.create!(
      parent_thread: @genesis,
      parent_bundle: b1,
      parent_generative_sequence: g1,
      child_thread: branch,
      child_order: 1
    )

    post thread_attach_branch_thread_project_sequence_path(@project, @genesis),
         params: {
           child_thread_id: branch.public_id,
           anchor_sequence_id: g2.public_id,
           anchor_bundle_id: b2.public_id,
           redirect_to: dest
         }

    assert_response :redirect
    node = ThreadNode.find_by(child_thread_id: branch.id)
    assert_equal b2.id, node.parent_bundle_id
    assert_equal g2.id, node.parent_generative_sequence_id
  end

  test "thread_attach_branch_thread rejects no-op and invalid anchor" do
    dest = open_project_path(@project)
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "SoloAnchor",
      intent: "s",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "s" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => solo.id }])
    branch = @project.sequences.create!(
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
      parent_thread: @genesis,
      parent_generative_sequence: solo,
      child_thread: branch,
      child_order: 1
    )

    post thread_attach_branch_thread_project_sequence_path(@project, @genesis),
         params: {
           child_thread_id: branch.public_id,
           anchor_sequence_id: solo.public_id,
           redirect_to: dest
         }

    assert_response :redirect
    assert_includes flash[:alert].to_s.downcase, "already"

    orphan = @project.sequences.create!(
      kind: :sequence,
      title: "Orphan",
      intent: "o",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "o" }],
      is_term: false
    )
    post thread_attach_branch_thread_project_sequence_path(@project, @genesis),
         params: {
           child_thread_id: branch.public_id,
           anchor_sequence_id: orphan.public_id,
           redirect_to: dest
         }
    assert_response :redirect
    assert_includes flash[:alert].to_s.downcase, "anchor"
  end

  test "thread_attach_branch_thread rejects cycle when child is ancestor of target parent" do
    dest = open_project_path(@project)
    inner = @project.sequences.create!(
      kind: :sequence,
      title: "Inner",
      intent: "i",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "i" }],
      is_term: false
    )
    h = @project.sequences.create!(
      kind: :sequence,
      title: "Hstep",
      intent: "h",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "h" }],
      is_term: false
    )
    k = @project.sequences.create!(
      kind: :sequence,
      title: "Kstep",
      intent: "k",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "k" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => inner.id }])

    mid = @project.sequences.create!(
      kind: :thread,
      title: "Mid",
      intent: "m",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    leaf = @project.sequences.create!(
      kind: :thread,
      title: "Leaf",
      intent: "l",
      position: @project.sequences.threads.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false,
      is_genesis: false,
      is_orphans: false
    )
    ThreadNode.create!(
      parent_thread: @genesis,
      parent_generative_sequence: inner,
      child_thread: mid,
      child_order: 1
    )
    mid.update!(steps_data: [{ "sequence_id" => h.id }])
    ThreadNode.create!(
      parent_thread: mid,
      parent_generative_sequence: h,
      child_thread: leaf,
      child_order: 1
    )
    leaf.update!(steps_data: [{ "sequence_id" => k.id }])

    post thread_attach_branch_thread_project_sequence_path(@project, leaf),
         params: {
           child_thread_id: mid.public_id,
           anchor_sequence_id: k.public_id,
           redirect_to: dest
         }

    assert_response :redirect
    assert_includes flash[:alert].to_s.downcase, "cycle"
    assert_equal @genesis.id, ThreadNode.find_by(child_thread_id: mid.id).parent_thread_id
  end

  test "thread_paste_sequence inserts before anchor on strand" do
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Solo",
      intent: "solo intent",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "solo step" }],
      is_term: false
    )
    source = @project.sequences.create!(
      kind: :sequence,
      title: "Source",
      intent: "source intent",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "copied step" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => solo.id }])

    payload = SequenceClipboardPayload.format_sequence(source)
    dest = open_project_path(@project)

    assert_difference -> { @project.sequences.generative_sequences.count }, +1 do
      post thread_paste_sequence_project_sequence_path(@project, @genesis),
           params: {
             autosave: "1",
             payload: payload,
             insert: "before",
             relative_kind: "sequence",
             relative_to_id: solo.public_id,
             redirect_to: dest,
             weave_thread: @genesis.public_id
           },
           headers: { "Accept" => "application/json" }
    end

    assert_response :created
    pairs = @genesis.reload.strand_step_pairs
    assert_equal :sequence, pairs[0][0]
    pasted = @project.sequences.generative_sequences.find(pairs[0][1])
    assert_equal "Source", pasted.title
    assert_equal "copied step", pasted.steps_data.first["content"]
    assert_equal solo.id, pairs[1][1]
  end

  test "thread_paste_sequence replace empty target without confirmation" do
    target = @project.sequences.create!(
      kind: :sequence,
      title: Sequence::DEFAULT_TITLE,
      intent: Sequence::DEFAULT_INTENT,
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "" }],
      is_term: false
    )
    source = @project.sequences.create!(
      kind: :sequence,
      title: "Replacement",
      intent: "new intent",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "new step" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => target.id }])

    payload = SequenceClipboardPayload.format_sequence(source)

    assert_no_difference -> { @project.sequences.generative_sequences.count } do
      post thread_paste_sequence_project_sequence_path(@project, @genesis),
           params: {
             autosave: "1",
             payload: payload,
             insert: "replace",
             target_sequence_id: target.public_id,
             redirect_to: open_project_path(@project),
             weave_thread: @genesis.public_id
           },
           headers: { "Accept" => "application/json" }
    end

    assert_response :ok
    target.reload
    assert_equal "Replacement", target.title
    assert_equal "new step", target.steps_data.first["content"]
  end

  test "thread_paste_sequence replace non-empty target requires confirmation" do
    target = @project.sequences.create!(
      kind: :sequence,
      title: "Existing",
      intent: "keep?",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "existing step" }],
      is_term: false
    )
    source = @project.sequences.create!(
      kind: :sequence,
      title: "Replacement",
      intent: "new intent",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "new step" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => target.id }])
    payload = SequenceClipboardPayload.format_sequence(source)

    post thread_paste_sequence_project_sequence_path(@project, @genesis),
         params: {
           autosave: "1",
           payload: payload,
           insert: "replace",
           target_sequence_id: target.public_id,
           redirect_to: open_project_path(@project),
           weave_thread: @genesis.public_id
         },
         headers: { "Accept" => "application/json" }

    assert_response :unprocessable_entity
    assert response.parsed_body["confirmation_required"]

    post thread_paste_sequence_project_sequence_path(@project, @genesis),
         params: {
           autosave: "1",
           payload: payload,
           insert: "replace",
           target_sequence_id: target.public_id,
           confirmed: "1",
           redirect_to: open_project_path(@project),
           weave_thread: @genesis.public_id
         },
         headers: { "Accept" => "application/json" }

    assert_response :ok
    target.reload
    assert_equal "Replacement", target.title
  end

  test "thread_paste_bundle inserts after anchor with deep-copied children" do
    child_a = @project.sequences.create!(
      kind: :sequence,
      title: "Pipe A",
      intent: "a",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "A1" }],
      is_term: false
    )
    child_b = @project.sequences.create!(
      kind: :sequence,
      title: "Pipe B",
      intent: "b",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "B1" }],
      is_term: false
    )
    source_bundle = @project.sequences.create!(
      kind: :bundle,
      title: Sequence::BUNDLE_DEFAULT_TITLE,
      intent: "x",
      position: @project.sequences.bundles.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => child_a.id }, { "sequence_id" => child_b.id }],
      is_term: false
    )
    source_bundle.update!(title: "Copied bundle")
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Anchor",
      intent: "a",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "anchor" }],
      is_term: false
    )
    @genesis.update!(steps_data: [{ "sequence_id" => solo.id }])

    payload = SequenceClipboardPayload.format_bundle(source_bundle.reload)

    assert_difference -> { @project.sequences.bundles.count }, +1 do
      assert_difference -> { @project.sequences.generative_sequences.count }, +2 do
        post thread_paste_bundle_project_sequence_path(@project, @genesis),
             params: {
               autosave: "1",
               payload: payload,
               insert: "after",
               relative_kind: "sequence",
               relative_to_id: solo.public_id,
               redirect_to: open_project_path(@project),
               weave_thread: @genesis.public_id
             },
             headers: { "Accept" => "application/json" }
      end
    end

    assert_response :created
    pairs = @genesis.reload.strand_step_pairs
    assert_equal :sequence, pairs[0][0]
    assert_equal :bundle, pairs[1][0]
    pasted_bundle = @project.sequences.bundles.find(pairs[1][1])
    assert_equal "Copied bundle", pasted_bundle.title
    child_titles = pasted_bundle.pipeline_generative_children_ordered.map(&:title)
    assert_equal ["Pipe A", "Pipe B"], child_titles
    assert_not_includes pasted_bundle.pipeline_generative_sequence_ids, child_a.id
  end

  test "thread_paste_sequence works across projects via self-contained payload" do
    other = Project.create!(name: "Other project", user: users(:alice))
    other_genesis = other.genesis_thread
    source = @project.sequences.create!(
      kind: :sequence,
      title: "Cross project",
      intent: "intent",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "cross" }],
      is_term: false
    )
    anchor = other.sequences.create!(
      kind: :sequence,
      title: "Anchor",
      intent: "a",
      position: other.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    other_genesis.update!(steps_data: [{ "sequence_id" => anchor.id }])
    payload = SequenceClipboardPayload.format_sequence(source)

    assert_difference -> { other.sequences.generative_sequences.count }, +1 do
      post thread_paste_sequence_project_sequence_path(other, other_genesis),
           params: {
             autosave: "1",
             payload: payload,
             insert: "before",
             relative_kind: "sequence",
             relative_to_id: anchor.public_id,
             redirect_to: open_project_path(other),
             weave_thread: other_genesis.public_id
           },
           headers: { "Accept" => "application/json" }
    end

    assert_response :created
    pasted = other.sequences.generative_sequences.order(:id).last
    assert_equal "Cross project", pasted.title
    assert_equal "cross", pasted.steps_data.first["content"]
  end

end
