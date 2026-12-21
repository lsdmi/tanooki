# frozen_string_literal: true

module ShowcaseUploadHelper
  def showcase_banner_upload
    Rack::Test::UploadedFile.new(showcase_banner_path, 'image/webp')
  end

  def showcase_lettering_upload
    Rack::Test::UploadedFile.new(showcase_lettering_path, 'image/png')
  end

  def opaque_lettering_upload
    Rack::Test::UploadedFile.new(opaque_lettering_path, 'image/png')
  end

  def legacy_banner_upload
    Rack::Test::UploadedFile.new(legacy_banner_path, 'image/webp')
  end

  private

  def showcase_banner_path
    write_showcase_image('showcase_banner.webp') do |path|
      Vips::Image.black(1920, 330).cast(:uchar).write_to_file(path)
    end
  end

  def showcase_lettering_path
    write_showcase_image('showcase_lettering.png') do |path|
      Vips::Image.black(480, 160, bands: 4).cast(:uchar).write_to_file(path)
    end
  end

  def opaque_lettering_path
    write_showcase_image('showcase_lettering_opaque.png') do |path|
      Vips::Image.black(480, 160).cast(:uchar).write_to_file(path)
    end
  end

  def legacy_banner_path
    write_showcase_image('showcase_banner_legacy.webp') do |path|
      Vips::Image.black(2000, 667).cast(:uchar).write_to_file(path)
    end
  end

  def write_showcase_image(name)
    path = Rails.root.join('tmp', name)
    FileUtils.mkdir_p(path.dirname)
    yield path.to_s unless path.exist?
    path
  end
end
