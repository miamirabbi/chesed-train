class ErrorsController < ApplicationController
  def not_found
    status = request.path == '/500' ? :internal_server_error : :not_found
    respond_to do |format|
      format.html { render status: status }
      format.any { head status }
    end
  end
end
