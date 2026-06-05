# frozen_string_literal: true

# Structured clipboard payloads for copy/paste of generative sequences and bundles.
class SequenceClipboardPayload
  VERSION = 1
  SEQUENCE_SENTINEL = "---PROMPTLAB_SEQUENCE_V1---"
  BUNDLE_SENTINEL = "---PROMPTLAB_BUNDLE_V1---"

  class ParseError < StandardError; end

  SequenceExport = Struct.new(:title, :intent, :steps, keyword_init: true)
  BundleExport = Struct.new(:title, :sequences, keyword_init: true)

  def self.export_sequence(sequence)
    raise ArgumentError, "expected generative sequence" unless sequence&.sequence?

    {
      "v" => VERSION,
      "kind" => "sequence",
      "title" => sequence.title.to_s,
      "intent" => sequence.intent.to_s,
      "steps" => export_steps(sequence.steps_data)
    }
  end

  def self.export_bundle(bundle)
    raise ArgumentError, "expected bundle" unless bundle&.bundle?

    {
      "v" => VERSION,
      "kind" => "bundle",
      "title" => bundle.title.to_s,
      "sequences" => bundle.pipeline_generative_children_ordered.map do |child|
        {
          "title" => child.title.to_s,
          "intent" => child.intent.to_s,
          "steps" => export_steps(child.steps_data)
        }
      end
    }
  end

  def self.format_sequence(sequence)
    "#{SEQUENCE_SENTINEL}\n#{export_sequence(sequence).to_json}"
  end

  def self.format_bundle(bundle)
    "#{BUNDLE_SENTINEL}\n#{export_bundle(bundle).to_json}"
  end

  def self.parse(text)
    return nil if text.blank?

    str = text.to_s
    if str.include?(SEQUENCE_SENTINEL)
      json = extract_json_after_sentinel(str, SEQUENCE_SENTINEL)
      payload = parse_json(json)
      return { kind: "sequence", payload: validate_sequence_payload!(payload) }
    end
    if str.include?(BUNDLE_SENTINEL)
      json = extract_json_after_sentinel(str, BUNDLE_SENTINEL)
      payload = parse_json(json)
      return { kind: "bundle", payload: validate_bundle_payload!(payload) }
    end

    nil
  end

  def self.parse_payload_param(raw)
    parsed = parse(raw)
    raise ParseError, "Invalid clipboard payload" unless parsed

    parsed
  end

  def self.export_steps(steps_data)
    Array.wrap(steps_data).filter_map do |raw|
      next unless raw.is_a?(Hash)

      { "content" => raw.stringify_keys.fetch("content", "").to_s }
    end
  end

  def self.validate_sequence_payload!(payload)
    raise ParseError, "Invalid sequence payload" unless payload.is_a?(Hash)
    raise ParseError, "Unsupported version" unless payload["v"] == VERSION
    raise ParseError, "Invalid kind" unless payload["kind"] == "sequence"
    raise ParseError, "Invalid title" unless payload["title"].is_a?(String)
    raise ParseError, "Invalid intent" unless payload["intent"].is_a?(String)
    raise ParseError, "Invalid steps" unless payload["steps"].is_a?(Array)

    payload["steps"].each do |step|
      raise ParseError, "Invalid step" unless step.is_a?(Hash) && step["content"].is_a?(String)
    end

    payload
  end

  def self.validate_bundle_payload!(payload)
    raise ParseError, "Invalid bundle payload" unless payload.is_a?(Hash)
    raise ParseError, "Unsupported version" unless payload["v"] == VERSION
    raise ParseError, "Invalid kind" unless payload["kind"] == "bundle"
    raise ParseError, "Invalid title" unless payload["title"].is_a?(String)
    raise ParseError, "Invalid sequences" unless payload["sequences"].is_a?(Array)

    payload["sequences"].each do |seq|
      validate_sequence_body!(seq)
    end

    payload
  end

  def self.validate_sequence_body!(seq)
    raise ParseError, "Invalid sequence entry" unless seq.is_a?(Hash)
    raise ParseError, "Invalid sequence title" unless seq["title"].is_a?(String)
    raise ParseError, "Invalid sequence intent" unless seq["intent"].is_a?(String)
    raise ParseError, "Invalid sequence steps" unless seq["steps"].is_a?(Array)

    seq["steps"].each do |step|
      raise ParseError, "Invalid step" unless step.is_a?(Hash) && step["content"].is_a?(String)
    end
  end

  def self.extract_json_after_sentinel(text, sentinel)
    idx = text.rindex(sentinel)
    raise ParseError, "Missing sentinel" unless idx

    text[(idx + sentinel.length)..].to_s.strip
  end

  def self.parse_json(json)
    JSON.parse(json)
  rescue JSON::ParserError
    raise ParseError, "Invalid JSON"
  end

  private_class_method :export_steps, :validate_sequence_body!, :extract_json_after_sentinel, :parse_json
end
