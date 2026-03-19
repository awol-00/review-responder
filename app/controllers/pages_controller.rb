class PagesController < ApplicationController
  def success
    @already = params[:already].present?
  end
end
