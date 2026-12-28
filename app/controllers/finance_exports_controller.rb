class FinanceExportsController < ApplicationController
  def show
    send_data(FinanceExport.csv, filename: FinanceExport::FILENAME, type: "text/csv; charset=utf-8",
                                 disposition: "attachment")
  end
end
