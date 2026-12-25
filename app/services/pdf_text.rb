module PdfText
  def self.normalize(value)
    value.to_s.encode(Encoding::Windows_1252, invalid: :replace, undef: :replace, replace: "?")
      .encode(Encoding::UTF_8)
  end
end
