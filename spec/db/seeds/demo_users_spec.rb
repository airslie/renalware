describe "Demo user seeds", type: :model do
  around do |example|
    original_env = ENV.to_h
    ENV.delete_if { |key, _| key.match?(/\ADEMO_(RENUO|CLIENT)_/) }
    example.run
  ensure
    ENV.replace(original_env)
  end

  before do
    Renalware::Role::ROLES.each { |name| Renalware::Role.find_or_create_by!(name:) }
  end

  def load_seed(name)
    load Rails.root.join("db/seeds/demo/system/#{name}.rb")
  end

  describe "site users" do
    before { load_seed("users") }

    it "only uses email addresses that cannot receive mail" do
      usernames = %w(superkch kchadmin kchdoc kchnurse kchguest rwdev)
      emails = Renalware::User.where(username: usernames).pluck(:email)

      expect(emails.size).to eq(usernames.size)
      expect(emails).to all(end_with("@example.invalid"))
    end

    it "does not give the developer user a known API token" do
      expect(Renalware::User.find_by!(username: "rwdev").authentication_token).to be_blank
    end
  end

  describe "login users" do
    def set_client_env(password: "first-password")
      ENV["DEMO_CLIENT_USERNAME"] = "sils"
      ENV["DEMO_CLIENT_EMAIL"] = "client@example.com"
      ENV["DEMO_CLIENT_PASSWORD"] = password
    end

    it "creates no users when the environment variables are missing" do
      expect { load_seed("login_users") }.not_to change(Renalware::User, :count)
    end

    it "creates an approved super admin who can prescribe" do
      set_client_env
      load_seed("login_users")

      user = Renalware::User.find_by!(username: "sils")
      expect(user).to have_attributes(email: "client@example.com", approved: true)
      expect(user.role_names).to include("super_admin", "prescriber", "hd_prescriber")
      expect(user).to be_valid_password("first-password")
    end

    it "resets the password when seeded again" do
      set_client_env
      load_seed("login_users")
      set_client_env(password: "second-password")

      expect { load_seed("login_users") }.not_to change(Renalware::User, :count)
      expect(Renalware::User.find_by!(username: "sils")).to be_valid_password("second-password")
    end

    it "fails when a username is set without a password" do
      ENV["DEMO_RENUO_USERNAME"] = "renuo"

      expect { load_seed("login_users") }.to raise_error(KeyError, /DEMO_RENUO_PASSWORD/)
    end
  end
end
