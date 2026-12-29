# frozen_string_literal: true

module Scanlators
  class Merge
    # Slugs from `bin/rails scanlators:merge[source_slug,target_slug]`.
    class Arguments
      def self.for(args)
        {
          source: Scanlator.with_deleted.find_by!(slug: args.fetch(:source_slug)),
          target: Scanlator.find_by!(slug: args.fetch(:target_slug)),
          admin: User.where(admin: true).order(:id).first!
        }
      end
    end
  end
end
