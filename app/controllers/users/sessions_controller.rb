class Users::SessionsController < Devise::SessionsController
  respond_to :json

  # JWT revocation runs in Rack middleware; `verify_signed_out_user` can run before
  # Warden sees the user and incorrectly returns 401.
  skip_before_action :verify_signed_out_user, only: :destroy
end
