# frozen_string_literal: true

module Fictions
  module Covers
    # Swaps an extra cover with the fiction's primary cover. Both images are read into memory before either
    # attachment is replaced, so neither file is lost when the old attachment is purged.
    class Promote
      Result = Data.define(:ok, :error)
      Snapshot = Data.define(:data, :filename, :content_type)

      def self.call(cover) = new(cover).call

      def initialize(cover)
        @cover = cover
        @fiction = cover.fiction
      end

      def call
        return failure(:missing_image) unless fiction.cover.attached? && cover.image.attached?

        Fiction.transaction { swap }
        Result.new(ok: true, error: nil)
      end

      private

      attr_reader :cover, :fiction

      def swap
        primary = snapshot(fiction.cover)
        extra = snapshot(cover.image)

        fiction.cover.attach(**attachable(extra))
        cover.image.attach(**attachable(primary))
      end

      def attachable(snap)
        { io: StringIO.new(snap.data), filename: snap.filename, content_type: snap.content_type }
      end

      def snapshot(attachment)
        Snapshot.new(data: attachment.download, filename: attachment.filename.to_s,
                     content_type: attachment.content_type)
      end

      def failure(reason)
        Result.new(ok: false, error: reason)
      end
    end
  end
end
