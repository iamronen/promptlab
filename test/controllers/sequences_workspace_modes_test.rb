# frozen_string_literal: true

require "test_helper"

class SequencesWorkspaceModesTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:alice)
    @project = Project.create!(name: "Mode project", user: users(:alice))
    @seq = @project.sequences.create!(
      kind: :sequence,
      title: "Alpha",
      intent: "intent",
      position: 1,
      steps_data: [ { "content" => "x" } ],
      is_term: false
    )
  end

  test "legacy browsing workspace_mode on sequence edit redirects to fabric URL" do
    get edit_project_sequence_path(@project, @seq, workspace_mode: "browsing")
    assert_response :redirect
    assert_redirected_to edit_project_sequence_path(@project, @seq)
    follow_redirect!
    assert_response :success
    assert_select ".workspace--one-pane"
    assert_select ".workspace-fabric"
    assert_select ".workspace-browse-nav-panel", count: 0
    assert_select ".workspace-weave-panel", count: 0
  end

  test "default edit renders fabric layout" do
    get edit_project_sequence_path(@project, @seq)
    assert_response :success
    assert_select ".workspace--one-pane"
    assert_select ".workspace-fabric"
    assert_select ".workspace-weave-panel", count: 0
    assert_select "#workspace-panel-assistant", count: 0
    assert_select ".workspace-browse-nav-panel", count: 0
  end

  test "fabric mode renders split hierarchy and empty thread panel without assistant" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    child = @project.sequences.create!(
      kind: :thread,
      title: "Branch strand",
      intent: Sequence::THREAD_DEFAULT_INTENT,
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_genesis: false,
      is_orphans: false,
      is_term: false
    )
    ThreadNode.create!(
      parent_thread_id: genesis.id,
      parent_bundle_id: nil,
      parent_generative_sequence_id: @seq.id,
      child_thread_id: child.id,
      child_order: 1
    )

    get edit_project_sequence_path(@project, @seq)
    assert_response :success
    assert_select ".workspace--one-pane"
    assert_select ".workspace-fabric"
    assert_select ".workspace-fabric-layout"
    assert_select ".workspace-fabric-hierarchy"
    assert_select ".workspace-fabric-hierarchy-resize-handle"
    assert_select ".workspace-fabric-layout[data-controller~='fabric-hierarchy-resize']"
    assert_select ".workspace-fabric-layout[data-controller~='fabric-assistant-resize']"
    assert_select ".workspace-fabric-thread-panel"
    assert_select "#workspace-fabric-panel-assistant"
    assert_select ".workspace-fabric-assistant-resize-handle"
    assert_select ".workspace-fabric-assistant-placeholder", text: "Interactive LLM chat will appear here."
    assert_select ".workspace-fabric-thread-panel-empty"
    assert_select ".fabric-thread-tree.fabric-thread-tree--explorer"
    assert_select "details.fabric-tree-node-thread[open]", count: 1
    assert_select "details.fabric-tree-node-thread:not([open])", count: 0
    assert_select "a.fabric-tree-thread-select[href*='weave_thread=']", minimum: 2
    assert_select "a.fabric-thread-menu-open[href*='weave_thread=#{genesis.public_id}']", text: "Open"
    assert_select "a.fabric-thread-menu-open[href*='weave_thread=#{child.public_id}']", text: "Open"
    assert_select ".fabric-thread-tree[data-controller='weave-panel']", count: 1
    assert_select "*[data-controller~='thread-workspace'][data-thread-workspace-fabric-mode-value='true']"
    assert_select "[data-thread-panel-id]", count: 0
    assert_select "#workspace-panel-assistant", count: 0
    assert_select ".workspace-weave-panel", count: 0
  end

  test "fabric mode with weave_thread renders thread panel index and editor" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    child = @project.sequences.create!(
      kind: :thread,
      title: "Branch strand",
      intent: Sequence::THREAD_DEFAULT_INTENT,
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_genesis: false,
      is_orphans: false,
      is_term: false
    )
    ThreadNode.create!(
      parent_thread_id: genesis.id,
      parent_bundle_id: nil,
      parent_generative_sequence_id: @seq.id,
      child_thread_id: child.id,
      child_order: 1
    )

    get edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id)
    assert_response :success
    assert_select "[data-thread-panel-id='#{genesis.public_id}']", count: 1
    assert_select ".workspace-thread-panel-index-pane"
    assert_select ".workspace-thread-panel-editor-pane"
    assert_select "a.fabric-tree-thread-select.is-selected[data-thread-id='#{genesis.public_id}']", count: 1
    assert_select ".workspace-fabric-thread-panel-empty", count: 0
  end

  test "fabric thread panel turbo frame request returns panel only" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    get edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id),
        headers: { "Turbo-Frame" => "fabric_thread_panel" }
    assert_response :success
    assert_select "turbo-frame#fabric_thread_panel.workspace-fabric-thread-strip", count: 1
    assert_select "[data-thread-panel-id='#{genesis.public_id}']", count: 1
    assert_select ".workspace-fabric-hierarchy", count: 0
    assert_select ".workspace-fabric-layout", count: 0
  end

  test "fabric tree thread links omit open_threads from href" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    get edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id, open_threads: genesis.public_id)
    assert_response :success
    assert_select "a.fabric-tree-thread-select[href*='weave_thread=#{genesis.public_id}']", minimum: 1
    assert_select "a.fabric-tree-thread-select[href*='open_threads']", count: 0
  end

  test "attach menu lists orphans thread child in attach-orphans flyout" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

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

    orphan_branch = @project.sequences.create!(
      kind: :thread,
      title: "Sequential for Software",
      intent: "branch",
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

    get edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id),
        headers: { "Turbo-Frame" => "fabric_thread_panel" }

    assert_response :success
    assert_select "button[data-submenu-id='attach-orphans']", text: /Orphans/
    assert_select "div[data-submenu-id='attach-orphans'] button", text: "Sequential for Software"
    assert_select ".workspace-thread-tf-order-submenu[data-submenu-id='attach-branch-thread']", minimum: 1
    assert_select ".workspace-thread-tf-order-submenu--nested-flyout-host", minimum: 1
    assert_select "form[data-turbo-frame='_top'][action*='thread_attach_branch_thread']", minimum: 1
  end

  test "move menu forms use turbo frame top in fabric panel" do
    genesis = @project.genesis_thread
    bundle = @project.sequences.create!(
      kind: :bundle,
      title: "Bundle A",
      intent: "a",
      position: @project.sequences.bundles.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => @seq.id }],
      is_term: false
    )
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }, { "bundle_id" => bundle.id }])

    child = @project.sequences.create!(
      kind: :thread,
      title: "Branch strand",
      intent: Sequence::THREAD_DEFAULT_INTENT,
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_genesis: false,
      is_orphans: false,
      is_term: false
    )
    ThreadNode.create!(
      parent_thread_id: genesis.id,
      parent_bundle_id: nil,
      parent_generative_sequence_id: @seq.id,
      child_thread_id: child.id,
      child_order: 1
    )

    get edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id),
        headers: { "Turbo-Frame" => "fabric_thread_panel" }

    assert_response :success
    assert_select "form[data-turbo-frame='_top'][action*='thread_move_sequence_to_thread']", minimum: 1
    assert_select "form[data-turbo-frame='_top'][action*='thread_move_bundle_to_thread']", minimum: 1
  end

  test "move from fabric panel refreshes hierarchy and lands on target thread" do
    genesis = @project.genesis_thread
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Solo",
      intent: "s",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "Strand anchor",
      intent: "a",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    genesis.update!(steps_data: [{ "sequence_id" => solo.id }, { "sequence_id" => g2.id }])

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
      parent_thread: genesis,
      parent_generative_sequence: solo,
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
      parent_thread: genesis,
      parent_generative_sequence: g2,
      child_thread: target,
      child_order: 1
    )

    fabric_dest = edit_project_sequence_path(@project, g2, weave_thread: genesis.public_id)

    post thread_move_sequence_to_thread_project_sequence_path(@project, genesis),
         params: {
           sequence_id: solo.public_id,
           target_thread_id: target.public_id,
           redirect_to: fabric_dest,
           weave_thread: genesis.public_id
         }

    assert_response :redirect
    follow_redirect!

    assert_response :success
    hierarchy = css_select(".workspace-fabric-hierarchy").first
    assert hierarchy, "expected fabric hierarchy on full-page redirect after move"
    assert_select "a.fabric-tree-thread-select.is-selected[aria-current='page'][data-thread-id='#{target.public_id}']", count: 1
    assert_select "[data-thread-panel-id='#{target.public_id}']", count: 1
    assert_select "[data-thread-panel-id='#{target.public_id}'] .workspace-thread-strand-row[data-strand-step='s:#{solo.public_id}']", minimum: 1

    target_details =
      hierarchy.css("details.fabric-tree-thread").find do |node|
        node.at_css("a.fabric-tree-thread-select[href*='#{target.public_id}']")
      end
    assert target_details, "expected target thread in fabric tree"
    assert target_details.at_css("a.fabric-tree-thread-select[href*='#{branch.public_id}']"),
           "expected branch nested under target in fabric tree after anchor migration"
  end

  test "attach from fabric panel refreshes hierarchy tree after redirect" do
    genesis = @project.genesis_thread
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "What is Sequential",
      intent: "q",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }, { "sequence_id" => g2.id }])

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

    orphan_branch = @project.sequences.create!(
      kind: :thread,
      title: "Sequential for Software",
      intent: "branch",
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

    fabric_dest = edit_project_sequence_path(@project, g2, weave_thread: genesis.public_id)

    post thread_attach_branch_thread_project_sequence_path(@project, genesis),
         params: {
           child_thread_id: orphan_branch.public_id,
           anchor_sequence_id: g2.public_id,
           redirect_to: fabric_dest
         }

    assert_response :redirect
    follow_redirect!

    assert_response :success
    hierarchy = css_select(".workspace-fabric-hierarchy").first
    assert hierarchy, "expected fabric hierarchy on full-page redirect after attach"
    genesis_details =
      hierarchy.css("details.fabric-tree-thread").find do |node|
        node.at_css("a.fabric-tree-thread-select[href*='#{genesis.public_id}']")
      end
    assert genesis_details, "expected genesis thread in fabric tree"
    assert genesis_details.at_css("a.fabric-tree-thread-select[href*='#{orphan_branch.public_id}']"),
           "expected attached thread nested under genesis in fabric tree"
  end

  test "destroy sequence from fabric panel refreshes hierarchy and reparents anchored branch to orphans" do
    genesis = @project.genesis_thread
    solo = @project.sequences.create!(
      kind: :sequence,
      title: "Solo",
      intent: "s",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "x" }],
      is_term: false
    )
    g2 = @project.sequences.create!(
      kind: :sequence,
      title: "Strand anchor",
      intent: "a",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "y" }],
      is_term: false
    )
    genesis.update!(steps_data: [{ "sequence_id" => solo.id }, { "sequence_id" => g2.id }])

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
      parent_thread: genesis,
      parent_generative_sequence: solo,
      child_thread: branch,
      child_order: 1
    )

    orphans = @project.orphans_thread
    fabric_dest = edit_project_sequence_path(@project, g2, weave_thread: genesis.public_id)

    get edit_project_sequence_path(@project, g2, weave_thread: genesis.public_id),
        headers: { "Turbo-Frame" => "fabric_thread_panel" }
    assert_response :success
    assert_select "form[data-turbo-frame='_top'][action*='sequences/#{solo.public_id}']", minimum: 1

    assert_difference -> { @project.sequences.generative_sequences.where(id: solo.id).count }, -1 do
      delete project_sequence_path(@project, solo),
             params: {
               redirect_to: fabric_dest,
               weave_thread: genesis.public_id
             }
    end

    assert_response :redirect
    follow_redirect!

    assert_response :success
    node = ThreadNode.find_by!(child_thread_id: branch.id)
    assert_equal orphans.id, node.parent_thread_id
    assert_not_equal solo.id, node.parent_generative_sequence_id

    hierarchy = css_select(".workspace-fabric-hierarchy").first
    assert hierarchy, "expected fabric hierarchy on full-page redirect after sequence delete"

    genesis_root =
      hierarchy.css(".fabric-thread-tree-root-item").find do |node_el|
        node_el.at_css("a.fabric-tree-thread-select[href*='#{genesis.public_id}']")
      end
    assert genesis_root, "expected genesis thread in fabric tree"
    assert_not genesis_root.at_css("a.fabric-tree-thread-select[href*='#{branch.public_id}']"),
               "expected branch removed from genesis subtree after anchor sequence delete"

    orphans_root =
      hierarchy.css(".fabric-thread-tree-root-item").find do |node_el|
        node_el.at_css("a.fabric-tree-thread-select[href*='#{orphans.public_id}']")
      end
    assert orphans_root, "expected orphans thread in fabric tree"
    assert orphans_root.at_css("a.fabric-tree-thread-select[href*='#{branch.public_id}']"),
           "expected branch nested under orphans in fabric tree"
    assert_select "[data-thread-panel-id='#{genesis.public_id}'] .workspace-thread-strand-row[data-strand-step='s:#{solo.public_id}']",
                  count: 0
  end

  test "fabric hierarchy links target fabric thread panel turbo frame" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    child = @project.sequences.create!(
      kind: :thread,
      title: "Branch strand",
      intent: Sequence::THREAD_DEFAULT_INTENT,
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_genesis: false,
      is_orphans: false,
      is_term: false
    )
    ThreadNode.create!(
      parent_thread_id: genesis.id,
      parent_bundle_id: nil,
      parent_generative_sequence_id: @seq.id,
      child_thread_id: child.id,
      child_order: 1
    )

    get edit_project_sequence_path(@project, @seq)
    assert_response :success
    assert_select "a.fabric-tree-thread-select[data-turbo-frame='fabric_thread_panel']", minimum: 2
    assert_select "a.fabric-tree-thread-select[data-action='click->weave-panel#select']", minimum: 2
    assert_select "a.fabric-thread-menu-open[data-turbo-frame='fabric_thread_panel']", minimum: 2
  end

  test "bundle edit renders fabric layout" do
    bundle = @project.sequences.create!(
      kind: :bundle,
      title: "Fabric bundle",
      intent: "fb",
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false
    )
    get edit_project_bundle_path(@project, bundle)
    assert_response :success
    assert_select ".workspace--one-pane"
    assert_select ".workspace-fabric"
    assert_select ".workspace-fabric-layout"
    assert_select ".workspace-fabric-hierarchy"
    assert_select ".workspace-fabric-thread-panel"
    assert_select "#workspace-fabric-panel-assistant"
    assert_select ".workspace-weave-panel", count: 0
    assert_select "#workspace-panel-assistant", count: 0
  end

  test "thread panel exposes layout and browse controls when strand has steps" do
    genesis = @project.genesis_thread
    bundle = @project.sequences.create!(
      kind: :bundle,
      title: "C",
      intent: "c",
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => @seq.id }],
      is_term: false
    )
    genesis.update!(steps_data: [{ "bundle_id" => bundle.id }])

    get edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id)
    assert_response :success
    assert_select ".workspace-thread-panel-toolbar"
    assert_select ".workspace-thread-panel-header .workspace-thread-panel-browse-controls", count: 0
    assert_select ".workspace-thread-panel-header .workspace-thread-panel-window-controls", count: 0
    assert_select ".workspace-thread-panel-toolbar .workspace-thread-panel-browse-controls button.workspace-thread-panel-win-btn", count: 2
    assert_select ".workspace-thread-panel-toolbar .workspace-thread-panel-window-controls button.workspace-thread-panel-win-btn", count: 3
    assert_select ".workspace-thread-panel-toolbar button[title='Index only']", count: 1
    assert_select ".workspace-thread-panel-toolbar button[title='Index and editor']", count: 1
    assert_select ".workspace-thread-panel-toolbar button[title='Editor only']", count: 1
  end

  test "workspace strand row renders thread-branch band with chip and link indicators when anchored" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    child = @project.sequences.create!(
      kind: :thread,
      title: "Branch strand",
      intent: Sequence::THREAD_DEFAULT_INTENT,
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_genesis: false,
      is_orphans: false,
      is_term: false
    )
    ThreadNode.create!(
      parent_thread_id: genesis.id,
      parent_bundle_id: nil,
      parent_generative_sequence_id: @seq.id,
      child_thread_id: child.id,
      child_order: 1
    )

    get edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id)
    assert_response :success
    assert_select ".thread-branch-strand-bridge-band", count: 1
    assert_select ".thread-branch-strand-bridge-band .sequence-thread-indicator", count: 1
    assert_select ".thread-branch-strand-bridge-band .thread-link-container", text: "Branch strand"
    assert_select ".thread-branch-strand-bridge-band .sequence-has-threads-indicator--strand-rail", count: 1
    assert_select ".workspace-thread-editor-step-rail.prompt-thread-editor-step-rail .thread-branch-strand-rail-marker",
                  count: 0
    assert_select %[turbo-frame#thread_editor_sequence_#{@seq.id}[src*='strand_thread_chip_parent']]
  end

  test "thread panel embeds lazy turbo frames in editor stack" do
    genesis = @project.genesis_thread
    bundle = @project.sequences.create!(
      kind: :bundle,
      title: "Strand bundle",
      intent: "i",
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => @seq.id }],
      is_term: false
    )
    genesis.update!(steps_data: [{ "bundle_id" => bundle.id }])

    get edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id)
    assert_response :success
    assert_select ".workspace-thread-panel-editor-stack turbo-frame#thread_editor_bundle_#{bundle.id}"
  end

  test "thread index lists bundle pipeline sequences with bundle-pipeline-index" do
    genesis = @project.genesis_thread
    bundle = @project.sequences.create!(
      kind: :bundle,
      title: "Strand bundle",
      intent: "i",
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => @seq.id }],
      is_term: false
    )
    genesis.update!(steps_data: [{ "bundle_id" => bundle.id }])

    get edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id)
    assert_response :success
    assert_select ".workspace-thread-bundle-pipeline-index[data-controller*='bundle-pipeline-index']"
    assert_select "li.workspace-thread-bundle-pipeline-item[data-pipeline-sequence-id='#{@seq.id}']"
    assert_select "button[data-action='thread-strand-panel#copyBundleAsText']", text: "Copy as text"
    assert_select "button[data-action='thread-strand-panel#copyBundleStructured']", text: "Copy Bundle"
    assert_select ".clipboard-paste-menu-group[data-clipboard-paste-group='sequence'][hidden]"
    assert_select ".clipboard-paste-menu-group[data-clipboard-paste-group='bundle'][hidden]"
    assert_select ".prompt-thread-index-drag-handle[data-action*='mousedown->thread-strand-panel#noteGripPress']"
  end

  test "strand sequence row menu includes structured copy and hidden paste groups" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    get edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id)
    assert_response :success
    assert_select "button[data-action='thread-strand-panel#toggleOrderSubmenu'][data-submenu-id='copy-sequence']", text: /Copy/
    assert_select "button[data-action='thread-strand-panel#copySequenceAsText']", text: "As Text"
    assert_select "button[data-action='thread-strand-panel#copySequenceStructured']", text: "As Sequence"
    assert_select "button[data-action='thread-strand-panel#pasteSequenceReplace']", text: "Replace"
    assert_select ".clipboard-paste-menu-group[data-clipboard-paste-group='sequence'][hidden]"
    assert_select ".clipboard-paste-menu-group[data-clipboard-paste-group='bundle'][hidden]"
  end

  test "inline thread bundle frame returns matching turbo frame id" do
    bundle = @project.sequences.create!(
      kind: :bundle,
      title: "B",
      intent: "i",
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_term: false
    )
    frame_id = "thread_editor_bundle_#{bundle.id}"
    get edit_project_bundle_path(@project, bundle),
        headers: { "Turbo-Frame" => frame_id }
    assert_response :success
    assert_select %[turbo-frame##{frame_id}]
  end

  test "thread embed bundle editor shows strand-prefixed pipeline step badge on bundle strand rail" do
    genesis = @project.genesis_thread
    seq_a = @seq
    seq_b = @project.sequences.create!(
      kind: :sequence,
      title: "Mid",
      intent: "i",
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "m" }],
      is_term: false
    )
    pipe_child = @project.sequences.create!(
      kind: :sequence,
      title: "In bundle",
      intent: "ib",
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "c" }],
      is_term: false
    )
    bundle = @project.sequences.create!(
      kind: :bundle,
      title: "Strand bundle",
      intent: "bi",
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [{ "sequence_id" => pipe_child.id }],
      is_term: false
    )
    genesis.update!(
      steps_data: [
        { "sequence_id" => seq_a.id },
        { "sequence_id" => seq_b.id },
        { "bundle_id" => bundle.id }
      ]
    )

    frame_id = "thread_editor_bundle_#{bundle.id}"
    get edit_project_bundle_path(@project, bundle, weave_thread: genesis.public_id),
        headers: { "Turbo-Frame" => frame_id }

    assert_response :success
    assert_select ".workspace-thread-editor-step-badge.bundle-pipeline-thread-child-strand-badge", text: "3.1"
    assert_select "span.bundle-thread-child-sequence-index", count: 0
    assert_select ".step-order-rail--thread-handle.prompt-thread-bundle-order-rail"
    assert_select ".thread-embed-sequence-step-drag-handle[data-action*='toggleThreadEmbedStepHandleMenu']"
    assert_select ".thread-embed-sequence-step-drag-handle[data-action*='mousedown->sequence-editor#armDrag']"
    assert_select ".nested-sequence-editor .step-order-rail--thread-handle.prompt-thread-step-handle-rail"
    assert_select ".step-menu-submenu-title", text: /Copy/
    assert_select "button[data-action='sequence-editor#copyPipelineChildAsText']", text: "As Text"
    assert_select "button[data-action='sequence-editor#copyPipelineChildStructured']", text: "As Sequence"
    assert_select ".clipboard-paste-menu-group[data-clipboard-paste-group='sequence'][hidden]"
  end

  test "inline thread sequence frame returns matching turbo frame id" do
    frame_id = "thread_editor_sequence_#{@seq.id}"
    get edit_project_sequence_path(@project, @seq),
        headers: { "Turbo-Frame" => frame_id }
    assert_response :success
    assert_select %[turbo-frame##{frame_id}]
    assert_select ".prompt-thread-step-handle-rail .thread-embed-sequence-step-drag-handle[data-action*='mousedown->sequence-editor#armDrag']"
    assert_select "[data-sequence-editor-add-step-affordance] .add-step-affordance", text: "Add Step"
    assert_select ".prompt-thread-steps-list button.add-step-button", count: 0
  end

  test "thread embed sequence frame shows thread-branch indicator when anchored child threads exist" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    child = @project.sequences.create!(
      kind: :thread,
      title: "Branch strand",
      intent: Sequence::THREAD_DEFAULT_INTENT,
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_genesis: false,
      is_orphans: false,
      is_term: false
    )
    ThreadNode.create!(
      parent_thread_id: genesis.id,
      parent_bundle_id: nil,
      parent_generative_sequence_id: @seq.id,
      child_thread_id: child.id,
      child_order: 1
    )

    frame_id = "thread_editor_sequence_#{@seq.id}"
    get edit_project_sequence_path(@project, @seq),
        headers: { "Turbo-Frame" => frame_id }

    assert_response :success
    assert_select "span.sequence-has-threads-indicator[aria-label=?]",
                  "This sequence branches to thread: Branch strand."
    assert_select ".sequence-thread-indicator", count: 1
    assert_select ".thread-link-container", text: "Branch strand"
    assert_select "div[data-sequence-editor-steps-end-anchor]"
  end

  test "thread embed sequence frame shows one thread indicator per anchored child thread" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    child_one = @project.sequences.create!(
      kind: :thread,
      title: "Alpha branch",
      intent: Sequence::THREAD_DEFAULT_INTENT,
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_genesis: false,
      is_orphans: false,
      is_term: false
    )
    child_two = @project.sequences.create!(
      kind: :thread,
      title: "Beta branch",
      intent: Sequence::THREAD_DEFAULT_INTENT,
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_genesis: false,
      is_orphans: false,
      is_term: false
    )
    ThreadNode.create!(
      parent_thread_id: genesis.id,
      parent_bundle_id: nil,
      parent_generative_sequence_id: @seq.id,
      child_thread_id: child_one.id,
      child_order: 1
    )
    ThreadNode.create!(
      parent_thread_id: genesis.id,
      parent_bundle_id: nil,
      parent_generative_sequence_id: @seq.id,
      child_thread_id: child_two.id,
      child_order: 2
    )

    frame_id = "thread_editor_sequence_#{@seq.id}"
    get edit_project_sequence_path(@project, @seq),
        headers: { "Turbo-Frame" => frame_id }

    assert_response :success
    assert_select ".sequence-thread-indicator", count: 2
    assert_select ".thread-link-container", text: "Alpha branch"
    assert_select ".thread-link-container", text: "Beta branch"
    assert_select "span.sequence-has-threads-indicator[aria-label=?]",
                  "This sequence branches to threads: Alpha branch, Beta branch."
  end

  test "thread embed sequence frame hides footer chip when strand_thread_chip_parent param set" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    child = @project.sequences.create!(
      kind: :thread,
      title: "Branch strand",
      intent: Sequence::THREAD_DEFAULT_INTENT,
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_genesis: false,
      is_orphans: false,
      is_term: false
    )
    ThreadNode.create!(
      parent_thread_id: genesis.id,
      parent_bundle_id: nil,
      parent_generative_sequence_id: @seq.id,
      child_thread_id: child.id,
      child_order: 1
    )

    frame_id = "thread_editor_sequence_#{@seq.id}"
    get edit_project_sequence_path(@project, @seq, strand_thread_chip_parent: "1"),
        headers: { "Turbo-Frame" => frame_id }

    assert_response :success
    assert_select ".thread-editor-thread-branch-indicator-tail", count: 0
    assert_select ".sequence-has-threads-indicator", count: 0
    assert_select ".sequence-thread-indicator", count: 0
    assert_select "div[data-sequence-editor-steps-end-anchor]"
  end

  test "thread embed sequence frame omits thread-branch indicator without anchored child threads" do
    frame_id = "thread_editor_sequence_#{@seq.id}"
    get edit_project_sequence_path(@project, @seq),
        headers: { "Turbo-Frame" => frame_id }
    assert_response :success
    assert_select ".sequence-has-threads-indicator", count: 0
    assert_select "div[data-sequence-editor-steps-end-anchor]", count: 0
  end

  test "bundle edit strips legacy browsing workspace_mode" do
    bundle = @project.sequences.create!(
      kind: :bundle,
      title: "B",
      intent: "t",
      position: 2,
      steps_data: [],
      is_term: false
    )
    get edit_project_bundle_path(@project, bundle, workspace_mode: "browsing")
    assert_redirected_to edit_project_bundle_path(@project, bundle)

    follow_redirect!
    assert_response :success
    assert_select ".workspace-fabric"
    assert_select ".workspace-browse-nav-panel", count: 0
    assert_select ".workspace-weave-panel", count: 0
  end

  test "genesis workspace panel omits lineage breadcrumb nav" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    get edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id)
    assert_response :success
    assert_select "[data-thread-panel-id='#{genesis.public_id}'] .workspace-thread-panel-title-breadcrumb", count: 0
  end

  test "non-genesis workspace panel renders lineage breadcrumb with thread-workspace ancestor actions" do
    genesis = @project.genesis_thread
    bundle = @project.sequences.create!(
      kind: :bundle,
      title: "Strand bundle",
      intent: "i",
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [ { "sequence_id" => @seq.id } ],
      is_term: false
    )
    genesis.update!(steps_data: [ { "bundle_id" => bundle.id } ])

    child = @project.sequences.create!(
      kind: :thread,
      title: "Branch strand",
      intent: Sequence::THREAD_DEFAULT_INTENT,
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [],
      is_genesis: false,
      is_orphans: false,
      is_term: false
    )
    ThreadNode.create!(
      parent_thread_id: genesis.id,
      parent_bundle_id: nil,
      parent_generative_sequence_id: @seq.id,
      child_thread_id: child.id,
      child_order: 1
    )

    branch_seq = @project.sequences.create!(
      kind: :sequence,
      title: "Branch step",
      intent: "br",
      position: @project.sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "b" }],
      is_term: false
    )
    child.update!(steps_data: [{ "sequence_id" => branch_seq.id }])

    get edit_project_sequence_path(@project, @seq, weave_thread: child.public_id)
    assert_response :success

    assert_select "[data-thread-panel-id='#{child.public_id}'] nav.workspace-thread-panel-title-breadcrumb", count: 1
    assert_select "[data-thread-panel-id='#{child.public_id}'] .workspace-thread-panel-title-breadcrumb-ellipsis", count: 0

    assert_select(
      "[data-thread-panel-id='#{child.public_id}'] a.workspace-thread-panel-title-breadcrumb-ancestor[href*='weave_thread=#{genesis.public_id}']",
      text: genesis.title,
      count: 1
    )

    assert_select "[data-thread-panel-id='#{child.public_id}'] span[data-workspace-thread-panel-title-target=currentTitle]",
                  text: child.title,
                  count: 1
  end

  test "deep thread lineage breadcrumb shows full trail up to five segments" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    mid = workspace_test_make_branch_thread!("Mid", genesis, @seq)
    mid_anchor = @project.sequences.generative_sequences.find(mid.strand_step_pairs.first.last)
    between = workspace_test_make_branch_thread!("Between", mid, mid_anchor)
    between_anchor = @project.sequences.generative_sequences.find(between.strand_step_pairs.first.last)
    leaf = workspace_test_make_branch_thread!("Leaf", between, between_anchor)

    get edit_project_sequence_path(
      @project,
      @seq,
      weave_thread: leaf.public_id
    )
    assert_response :success

    assert_select "[data-thread-panel-id='#{leaf.public_id}'] .workspace-thread-panel-title-breadcrumb-ellipsis", count: 0
    assert_select "[data-thread-panel-id='#{leaf.public_id}'] a.workspace-thread-panel-title-breadcrumb-ancestor[href*='weave_thread=']",
                  count: 3
    assert_select "[data-thread-panel-id='#{leaf.public_id}'] span[data-workspace-thread-panel-title-target=currentTitle]",
                  text: leaf.title,
                  count: 1
  end

  test "very deep thread lineage breadcrumb shows ellipsis after five segments" do
    genesis = @project.genesis_thread
    genesis.update!(steps_data: [{ "sequence_id" => @seq.id }])

    mid = workspace_test_make_branch_thread!("Mid", genesis, @seq)
    mid_anchor = @project.sequences.generative_sequences.find(mid.strand_step_pairs.first.last)
    between = workspace_test_make_branch_thread!("Between", mid, mid_anchor)
    between_anchor = @project.sequences.generative_sequences.find(between.strand_step_pairs.first.last)
    deeper = workspace_test_make_branch_thread!("Deeper", between, between_anchor)
    deeper_anchor = @project.sequences.generative_sequences.find(deeper.strand_step_pairs.first.last)
    deeper2 = workspace_test_make_branch_thread!("Deeper2", deeper, deeper_anchor)
    deeper2_anchor = @project.sequences.generative_sequences.find(deeper2.strand_step_pairs.first.last)
    leaf = workspace_test_make_branch_thread!("Leaf", deeper2, deeper2_anchor)

    get edit_project_sequence_path(
      @project,
      @seq,
      weave_thread: leaf.public_id
    )
    assert_response :success

    assert_select "[data-thread-panel-id='#{leaf.public_id}'] .workspace-thread-panel-title-breadcrumb-ellipsis", count: 1
    assert_select "[data-thread-panel-id='#{leaf.public_id}'] a.workspace-thread-panel-title-breadcrumb-ancestor[href*='weave_thread=']",
                  count: 4
    assert_select "[data-thread-panel-id='#{leaf.public_id}'] span[data-workspace-thread-panel-title-target=currentTitle]",
                  text: leaf.title,
                  count: 1
  end

  test "open project redirects to sequence editor with genesis weave thread" do
    genesis = @project.genesis_thread
    get open_project_path(@project)
    assert_redirected_to edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id)
    refute_match(/workspace_shell/, @response.redirect_url)
  end

  test "open project ignores stale workspace_shell query param" do
    genesis = @project.genesis_thread
    get open_project_path(@project, workspace_shell: "v2")
    assert_redirected_to edit_project_sequence_path(@project, @seq, weave_thread: genesis.public_id)
    refute_match(/workspace_shell/, @response.redirect_url)
  end

  test "sequence edit uses unified application shell and project tool" do
    get edit_project_sequence_path(@project, @seq)
    assert_response :success
    assert_select ".application-shell"
    assert_select ".tool-container--full"
    assert_select ".workspace-shell"
    assert_select '*[data-controller~="workspace-font-size"]'
    assert_select '*[data-workspace-font-size-target="scaleRoot"]'
    assert_select "button[aria-label='Smaller workspace text']"
    assert_select "button[aria-label='Default workspace text size']"
    assert_select "button[aria-label='Larger workspace text']"
    assert_select ".tool-heading-title", text: /Project: Mode project/
    assert_select "[role='group'][aria-label='Project tool mode']"
    assert_select "[role='group'][aria-label='Project tool mode'] a", text: "Fabric"
    assert_select "[role='group'][aria-label='Project tool mode'] a", text: "Sequencing", count: 0
  end

  test "settings workspace mode renders project settings panel in tool body" do
    get edit_project_sequence_path(@project, @seq, workspace_mode: "settings")
    assert_response :success
    assert_select ".workspace-settings-panel"
    assert_select ".project-settings-panel-body"
    assert_select "h2", text: "Mode project"
    assert_select ".project-settings-sharing-section"
    assert_select "input[role='switch'].project-sharing-switch__input[data-project-sharing-target='toggle']"
    assert_select ".project-share-card", count: 0
    assert_select "[role='group'][aria-label='Project tool mode'] a[aria-current='page'][aria-label='Project settings']"
  end

  test "making workspace mode renders kanban board with mode toggle" do
    taxonomy =
      @project.taxonomies.create!(
        name: "Stage",
        cardinality: :one,
        process_tracking: true,
        single_select_ui: "dropdown",
        position: 1
      )
    todo = taxonomy.taxonomy_terms.create!(label: "Todo", position: 1)
    taxonomy.taxonomy_terms.create!(label: "Done", position: 2, process_end_state: true)

    get edit_project_sequence_path(@project, @seq, workspace_mode: "making")
    assert_response :success
    assert_select ".workspace-process-board"
    assert_select "turbo-frame#process_board"
    assert_select "[data-controller='process-card-modal']"
    assert_select "dialog.process-card-modal-dialog"
    assert_select "turbo-frame#process_card_modal"
    assert_select ".workspace-shell--making"
    assert_select "[role='group'][aria-label='Project tool mode'] a", text: "Fabric"
    assert_select "[role='group'][aria-label='Project tool mode'] a", text: "Making"
    assert_select "[role='group'][aria-label='Project tool mode'] a", text: "Made"
    assert_select "[role='group'][aria-label='Project tool mode'] a[aria-current='page']", text: "Making"
    assert_select "[role='group'][aria-label='Editor mode']", count: 0
    assert_select ".workspace-process-column", count: 2
    assert_select ".tool-part-header", text: /Todo/
    assert_select ".tool-part-header", text: /Done/, count: 0
    assert_select ".tool-part-header", text: /Unassigned/
    assert_select ".workspace-process-task-card", text: /Alpha/
    assert_select "button.workspace-process-task-card[data-process-card-modal-url]"
    assert_select "a.workspace-process-task-card", count: 0

    TaxonomyAssignment.create!(
      project: @project,
      sequence: @seq,
      taxonomy: taxonomy,
      taxonomy_term: todo,
      label_snapshot: todo.label,
      assigned_at: Time.current
    )

    get edit_project_sequence_path(@project, @seq, workspace_mode: "making")
    assert_response :success
    assert_select ".tool-part-header", text: /Todo/ do |headers|
      column = headers.first.ancestors(".workspace-process-column").first
      assert column.at_css(".workspace-process-task-card[aria-label*='Alpha']")
    end
    assert_select ".workspace-process-column", count: 1
    assert_select ".tool-part-header", text: /Unassigned/, count: 0
  end

  test "legacy process workspace_mode redirects to making" do
    get edit_project_sequence_path(@project, @seq, workspace_mode: "process")
    assert_redirected_to edit_project_sequence_path(@project, @seq, workspace_mode: "making")
  end

  test "made workspace mode renders vertical timeline" do
    taxonomy =
      @project.taxonomies.create!(
        name: "Stage",
        cardinality: :one,
        process_tracking: true,
        single_select_ui: "dropdown",
        position: 1
      )
    done = taxonomy.taxonomy_terms.create!(label: "Done", position: 1, process_end_state: true)
    assigned_at = Time.zone.parse("2026-04-01 09:15")
    assigned_date = assigned_at.to_date
    TaxonomyAssignment.create!(
      project: @project,
      sequence: @seq,
      taxonomy: taxonomy,
      taxonomy_term: done,
      label_snapshot: done.label,
      assigned_at: assigned_at
    )

    get edit_project_sequence_path(@project, @seq, workspace_mode: "made")
    assert_response :success
    assert_select "main.workspace-made[aria-label='Made']"
    assert_select "turbo-frame#made_board"
    assert_select ".workspace-shell--made"
    assert_select "[role='group'][aria-label='Project tool mode'] a[aria-current='page']", text: "Made"
    assert_select ".workspace-made-timeline"
    assert_select ".workspace-made-timeline-date-group", count: 1
    assert_select "time[datetime='#{assigned_date.iso8601}']"
    assert_select ".workspace-made-timeline-date", count: 1
    assert_select ".workspace-process-board", count: 0
  end

  test "making mode shows bundle card when taxonomy applies to bundles" do
    taxonomy =
      @project.taxonomies.create!(
        name: "Stage",
        cardinality: :one,
        process_tracking: true,
        single_select_ui: "dropdown",
        applies_to_bundles: true,
        position: 1
      )
    doing = taxonomy.taxonomy_terms.create!(label: "Doing", position: 1)
    pipeline_seq =
      @project.sequences.create!(
        kind: :sequence,
        title: "Ship bundle",
        intent: "t",
        position: 2,
        steps_data: [{ "content" => "x" }],
        is_term: false
      )
    bundle =
      @project.sequences.create!(
        kind: :bundle,
        title: "Ship bundle",
        intent: "t",
        position: 1,
        steps_data: [{ "sequence_id" => pipeline_seq.id }],
        is_term: false
      )
    TaxonomyAssignment.create!(
      project: @project,
      sequence: bundle,
      taxonomy: taxonomy,
      taxonomy_term: doing,
      label_snapshot: doing.label,
      assigned_at: Time.current
    )

    get edit_project_bundle_path(@project, bundle, workspace_mode: "making")
    assert_response :success
    assert_select ".workspace-process-board"
    assert_select "button.workspace-process-task-card[data-process-card-modal-url*='#{bundle.public_id}']", text: /Ship bundle/
    assert_select "a.workspace-process-task-card", count: 0
    assert_select ".tool-part-header", text: /Doing/ do |headers|
      column = headers.first.ancestors(".workspace-process-column").first
      assert column.at_css("button.workspace-process-task-card[data-process-card-modal-url*='#{bundle.public_id}']")
    end
  end

  test "making mode without taxonomy shows empty state" do
    get edit_project_sequence_path(@project, @seq, workspace_mode: "making")
    assert_response :success
    assert_select ".workspace-process-empty"
    assert_select ".workspace-process-board", count: 0
    assert_select "a.prompt-btn-primary", text: "Open project settings"
  end

  test "default edit still renders fabric not making" do
    get edit_project_sequence_path(@project, @seq)
    assert_response :success
    assert_select ".workspace-fabric"
    assert_select ".workspace-process-board", count: 0
  end

  test "bundle edit legacy browsing redirect drops workspace_mode from URL" do
    bundle = @project.sequences.create!(
      kind: :bundle,
      title: "B",
      intent: "t",
      position: 2,
      steps_data: [],
      is_term: false
    )
    get edit_project_bundle_path(@project, bundle, workspace_mode: "browsing")
    target = URI.parse(@response.redirect_url)
    q = Rack::Utils.parse_query(target.query)
    assert q["workspace_mode"].blank?
  end

  # Regression: flex: 0 1 auto on the maximized editor pane prevents the pane from filling the column
  # height, so .workspace-thread-panel-editor-stack never gets a bounded height and loses its scrollbar (v1).
  test "thread panel editor column stylesheet keeps flex growth for inner vertical scroll" do
    css = Rails.root.join("app/assets/tailwind/application.css").read
    assert_includes css, "Thread editor column — scroll contract",
                    "keep the scroll-contract comment next to the maximized editor-pane flex rules (Tailwind components layer)"

    pane_block = css[/
      \.workspace-thread-panel-root--maximized \s+
      \.workspace-thread-panel-editor-pane \s*
      \{[^}]*\} /mx]
    assert pane_block, "expected .workspace-thread-panel-root--maximized .workspace-thread-panel-editor-pane block"
    assert_match(/flex:\s*1\s+1\s+auto/, pane_block)
    assert_match(/min-height:\s*0/, pane_block)
  end

  # Regression: strand-host refactor inserted wrappers without flex growth, breaking editor-stack scroll.
  test "thread panel strand host stylesheet keeps flex growth for editor scroll chain" do
    css = Rails.root.join("app/assets/tailwind/application.css").read
    assert_includes css, "strand-host → strand-workspace → split",
                    "keep the full scroll-chain comment in the editor scroll contract block"

    host_block = css[/
      \.workspace-thread-panel-root--maximized \s+
      \.workspace-thread-panel-strand-host \s*
      \{[^}]*\} /mx]
    assert host_block, "expected .workspace-thread-panel-root--maximized .workspace-thread-panel-strand-host block"
    assert_match(/flex:\s*1\s+1\s+auto/, host_block)
    assert_match(/min-height:\s*0/, host_block)
    assert_match(/overflow:\s*hidden/, host_block)

    workspace_block = css[/
      \.workspace-thread-panel-root--maximized \s+
      \.workspace-thread-panel-strand-workspace \s*
      \{[^}]*flex:\s*1\s+1\s+auto[^}]*\} /mx]
    assert workspace_block, "expected .workspace-thread-panel-root--maximized .workspace-thread-panel-strand-workspace block with flex: 1 1 auto"
    assert_match(/min-height:\s*0/, workspace_block)
    assert_match(/overflow:\s*hidden/, workspace_block)
  end

  def workspace_test_make_branch_thread!(title, parent_thread, anchor_sequence)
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
      parent_thread_id: parent_thread.id,
      parent_bundle_id: nil,
      parent_generative_sequence_id: anchor_sequence.id,
      child_thread_id: th.id,
      child_order: 1
    )
    inner = @project.sequences.create!(
      kind: :sequence,
      title: "#{title} seq",
      intent: "s",
      position: @project.sequences.generative_sequences.maximum(:position).to_i + 1,
      steps_data: [{ "content" => "c" }],
      is_term: false
    )
    th.update!(steps_data: [{ "sequence_id" => inner.id }])
    th.reload
  end
end
