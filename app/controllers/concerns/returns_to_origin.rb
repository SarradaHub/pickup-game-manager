module ReturnsToOrigin
  extend ActiveSupport::Concern

  private

  # Modal saves return to the screen that opened the dialog. Direct URLs keep the record page.
  def redirect_after_save(record, notice:, status: nil)
    if params[:from_modal] == "1"
      redirect_back_or_to(record, notice:, status: :see_other)
    elsif status
      redirect_to(record, notice:, status:)
    else
      redirect_to(record, notice:)
    end
  end

  def form_modal_frame_request?
    turbo_frame_request_id == "form_modal"
  end
end
