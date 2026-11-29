require "vips"
class PhotoOptimizer
  MAX_DIMENSION = 1200
  MAX_OPTIMIZED_BYTES = 300.kilobytes
  MIN_DIMENSION = 320

  class InvalidImage < StandardError; end
  def self.call(upload)
    raise InvalidImage, "Selecione JPEG, PNG ou WebP de até 10 MB." unless upload.respond_to?(:tempfile) && upload.size.between?(1, 10.megabytes)
    mime = Marcel::MimeType.for(upload.tempfile, name: upload.original_filename)
    raise InvalidImage, "Formato de imagem não permitido." unless mime.in?(Article::COVER_CONTENT_TYPES)
    source = upload.tempfile.path
    # Read dimensions before decoding pixels to reject decompression bombs.
    header = Vips::Image.new_from_file(source, access: :sequential)
    raise InvalidImage, "A imagem deve ter até 40 megapixels e 16000 px por lado." if header.width * header.height > 40_000_000 || [ header.width, header.height ].max > 16000
    image = Vips::Image.thumbnail(source, MAX_DIMENSION, height: MAX_DIMENSION, size: :down).copy_memory
    buffer = image.webpsave_buffer(Q: 82, strip: true)
    # Match photos already registered by the gallery before adaptive compression.
    fingerprint = Digest::SHA256.hexdigest(buffer)
    image, buffer = compress(image) if buffer.bytesize > MAX_OPTIMIZED_BYTES
    { fingerprint: fingerprint, bytes: buffer, original_bytes: upload.size, optimized_bytes: buffer.bytesize, width: image.width, height: image.height }
  rescue Vips::Error
    raise InvalidImage, "Não foi possível decodificar esta imagem. Selecione um arquivo válido."
  end

  def self.compress(image)
    buffer = image.webpsave_buffer(Q: 68, strip: true)
    dimension = [ image.width, image.height ].max
    resized = image
    while buffer.bytesize > MAX_OPTIMIZED_BYTES
      raise InvalidImage, "Não foi possível comprimir a imagem para até 300 KB." if dimension <= MIN_DIMENSION

      dimension = [ (dimension * 0.8).floor, MIN_DIMENSION ].max
      resized = image.thumbnail_image(dimension, height: dimension, size: :down)
      buffer = resized.webpsave_buffer(Q: 68, strip: true)
    end
    [ resized, buffer ]
  end
  private_class_method :compress
end
