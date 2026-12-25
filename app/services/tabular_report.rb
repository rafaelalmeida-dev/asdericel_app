require "csv"

class TabularReport
  attr_reader :title, :headers, :rows, :totals

  def initialize(title:, headers:, rows:, totals: {})
    @title = title
    @headers = headers
    @rows = rows
    @totals = totals
  end

  def csv
    CSV.generate do |output|
      output << headers
      rows.each { |row| output << row.map { |value| csv_cell(value) } }
    end
  end

  def xlsx
    package = Axlsx::Package.new
    package.workbook.add_worksheet(name: "Relatório") do |sheet|
      sheet.add_row [title]
      sheet.add_row(totals.keys) if totals.any?
      sheet.add_row(totals.values) if totals.any?
      header_style = package.workbook.styles.add_style(b: true)
      sheet.add_row headers, style: header_style
      rows.each { |row| sheet.add_row row, types: Array.new(headers.size, :string) }
    end
    package.to_stream.read
  end

  def pdf
    Prawn::Document.new(page_size: "A4", page_layout: :landscape, margin: 32) do |pdf|
      pdf.text PdfText.normalize(title), size: 18, style: :bold, color: "194777"
      if totals.any?
        pdf.move_down 8
        pdf.text PdfText.normalize(totals.map { |label, value| "#{label}: #{value}" }.join("   "))
      end
      pdf.move_down 12
      if rows.empty?
        pdf.text "Nenhum resultado encontrado."
      else
        data = [headers, *rows].map { |row| row.map { |value| PdfText.normalize(value) } }
        pdf.table(data, header: true, width: pdf.bounds.width,
          column_widths: Array.new(headers.size, pdf.bounds.width / headers.size),
          cell_style: { size: 8, overflow: :shrink_to_fit, padding: 5 }) do
          row(0).font_style = :bold
          row(0).background_color = "EDF3F8"
        end
      end
    end.render
  end

  private

  def csv_cell(value)
    return value unless value.is_a?(String) && value.match?(/\A(?:\s*[=+\-@]|[\t\r])/)

    "'#{value}"
  end
end
