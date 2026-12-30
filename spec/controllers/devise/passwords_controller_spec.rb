require 'rails_helper'

RSpec.describe 'Passwords Controller', type: :request do
  it 'forwards the requested redirect to password recovery' do
    user = create(:user)
    redirect_url = 'settings/billing?plan_handle=growth&shop=store.myshopify.com'
    allow(User).to receive(:from_email).with(user.email).and_return(user)
    allow(user).to receive(:send_reset_password_instructions)

    post user_password_path, params: { email: user.email, redirect_url: redirect_url, sso_account_id: '42' }, as: :json

    expect(user).to have_received(:send_reset_password_instructions).with(redirect_url: redirect_url, sso_account_id: '42')
    expect(response).to have_http_status(:ok)
  end

  context 'when password login is disabled' do
    around { |example| with_modified_env(DISABLE_PASSWORD_LOGIN: 'true') { example.run } }

    it 'rejects reset requests' do
      post user_password_path, params: { email: create(:user).email }, as: :json

      expect(response).to have_http_status(:forbidden)
    end

    it 'does not sign in with a reset token' do
      token = create(:user).send(:set_reset_password_token)

      put user_password_path,
          params: { reset_password_token: token, password: 'Password2!', password_confirmation: 'Password2!' },
          as: :json

      expect(response).to have_http_status(:forbidden)
      expect(response.headers['access-token']).to be_blank
    end
  end
end
