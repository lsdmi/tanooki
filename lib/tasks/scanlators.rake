# frozen_string_literal: true

namespace :scanlators do
  desc 'List live teams that share a normalized title'
  task duplicates: :environment do
    puts Scanlators::DuplicateGroups.new.to_tsv
  end

  desc 'Merge a duplicate team into another. DRY_RUN=1 prints row counts and writes nothing'
  task :merge, %i[source_slug target_slug] => :environment do |_task, args|
    puts Scanlators::Merge.call(**Scanlators::Merge::Arguments.for(args))
  end
end
