class Api::DashboardController < AdminApplicationController
  def index
    data = DashboardService.new(current_user).call
    render json: data, status: :ok
  end
end
