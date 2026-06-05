# frozen_string_literal: true

require "test_helper"

class SequenceClipboardPayloadTest < ActiveSupport::TestCase
  setup do
    @project = Project.create!(name: "Clipboard project", user: users(:alice))
  end

  test "export_sequence includes title intent and steps" do
    seq = @project.sequences.create!(
      kind: :sequence,
      title: "My seq",
      intent: "Do it",
      position: 1,
      steps_data: [{ "content" => "<p>Step one</p>" }],
      is_term: false
    )

    payload = SequenceClipboardPayload.export_sequence(seq)

    assert_equal 1, payload["v"]
    assert_equal "sequence", payload["kind"]
    assert_equal "My seq", payload["title"]
    assert_equal "Do it", payload["intent"]
    assert_equal [{ "content" => "<p>Step one</p>" }], payload["steps"]
  end

  test "export_bundle includes title and nested sequences" do
    child = @project.sequences.create!(
      kind: :sequence,
      title: "Child",
      intent: "Child intent",
      position: 1,
      steps_data: [{ "content" => "A" }],
      is_term: false
    )
    bundle = @project.sequences.create!(
      kind: :bundle,
      title: Sequence::BUNDLE_DEFAULT_TITLE,
      intent: "ignored",
      position: 2,
      steps_data: [{ "sequence_id" => child.id }],
      is_term: false
    )
    bundle.update!(title: "My bundle")

    payload = SequenceClipboardPayload.export_bundle(bundle.reload)

    assert_equal "bundle", payload["kind"]
    assert_equal "My bundle", payload["title"]
    assert_equal 1, payload["sequences"].size
    assert_equal "Child", payload["sequences"][0]["title"]
    assert_equal [{ "content" => "A" }], payload["sequences"][0]["steps"]
  end

  test "format and parse round-trip for sequence" do
    seq = @project.sequences.create!(
      kind: :sequence,
      title: "Round trip",
      intent: "Intent",
      position: 1,
      steps_data: [{ "content" => "Step" }],
      is_term: false
    )

    text = SequenceClipboardPayload.format_sequence(seq)
    parsed = SequenceClipboardPayload.parse(text)

    assert_equal "sequence", parsed[:kind]
    assert_equal "Round trip", parsed[:payload]["title"]
  end

  test "parse returns nil for plain copy text" do
    assert_nil SequenceClipboardPayload.parse("1. Only step\n")
  end

  test "parse rejects invalid JSON" do
    text = "#{SequenceClipboardPayload::SEQUENCE_SENTINEL}\n{not json"
    assert_raises(SequenceClipboardPayload::ParseError) do
      SequenceClipboardPayload.parse_payload_param(text)
    end
  end
end
