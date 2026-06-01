# frozen_string_literal: true

namespace :weave_threads do
  desc "List structural root threads (no inbound ThreadNode) for a project. Args: project_name"
  task :inspect_roots, [:project_name] => :environment do |_t, args|
    project = find_project!(args[:project_name])
    inbound = ThreadNode.where(child_thread_id: project.sequences.threads.select(:id)).distinct.pluck(:child_thread_id)
    roots = project.sequences.threads.where.not(id: inbound).order(:position, :id)

    puts "Project: #{project.name} (#{project.public_id})"
    roots.each do |thread|
      flags = []
      flags << "genesis" if thread.is_genesis?
      flags << "orphans" if thread.is_orphans?
      flag_txt = flags.any? ? " [#{flags.join(', ')}]" : " [UNANCHORED ROOT]"
      puts "  - #{thread.title} (id=#{thread.id}, public_id=#{thread.public_id})#{flag_txt}"
    end
  end

  desc "Re-anchor a branch thread under a parent strand anchor. " \
       "Args: project_name, child_thread_title, parent_thread_title, anchor_sequence_title"
  task :reanchor,
       %i[project_name child_thread_title parent_thread_title anchor_sequence_title] => :environment do |_t, args|
    project = find_project!(args[:project_name])
    child = find_thread_by_title!(project, args[:child_thread_title], "child")
    parent = find_thread_by_title!(project, args[:parent_thread_title], "parent")
    anchor = project.sequences.generative_sequences.find_by(title: args[:anchor_sequence_title].to_s)
    unless anchor
      abort "Anchor sequence not found with title: #{args[:anchor_sequence_title].inspect}"
    end

    node = WeaveThreadOrphanReparent.reanchor!(
      child_thread: child,
      parent_thread: parent,
      anchor_sequence: anchor
    )
    puts "Re-anchored #{child.title} under #{parent.title} at #{anchor.title} (ThreadNode id=#{node.id})"
  end

  desc "Re-parent all unanchored branch threads to the project Orphans thread"
  task :reparent_unanchored, [:project_name] => :environment do |_t, args|
    project = find_project!(args[:project_name])
    count = WeaveThreadOrphanReparent.new(project).reparent_all_unanchored!
    puts "Re-parented #{count} unanchored thread(s) to Orphans"
  end

  desc "Repair Sequential project: re-parent Sequential for Software to Orphans"
  task repair_sequential: :environment do
    project = find_project!("Sequential")
    child = find_thread_by_title!(project, "Sequential for Software", "child")
    WeaveThreadOrphanReparent.reparent_to_orphans!(child)
    orphans = project.orphans_thread
    puts "Re-parented #{child.title} under #{orphans.title} (Orphans thread id=#{orphans.id})"
  end

  def find_project!(name)
    n = name.to_s.strip
    abort "project_name is required" if n.blank?

    project = Project.find_by(name: n)
    abort "Project not found: #{n.inspect}" unless project

    project
  end

  def find_thread_by_title!(project, title, label)
    t = title.to_s.strip
    abort "#{label} thread title is required" if t.blank?

    matches = project.sequences.threads.where(title: t).order(:id).to_a
    abort "No thread titled #{t.inspect}" if matches.empty?
    abort "Multiple threads titled #{t.inspect}: ids=#{matches.map(&:id).join(', ')}" if matches.size > 1

    matches.first
  end
end
