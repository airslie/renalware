require_relative "../../seeds_helper"

# Personal logins for a hosted demo. Each one is only created if its username ENV var is set.
# Seeding again resets the password.
module Renalware
  extend SeedsHelper

  Rails.benchmark "Adding Demo Login Users" do
    %w(RENUO CLIENT).each do |name|
      username = ENV.fetch("DEMO_#{name}_USERNAME", nil)
      next if username.blank?

      password = ENV.fetch("DEMO_#{name}_PASSWORD")

      create_seed_user(
        username:,
        given_name: name.capitalize,
        family_name: "Admin",
        email: ENV.fetch("DEMO_#{name}_EMAIL"),
        password:,
        approved: true,
        signature: "#{name.capitalize} Admin",
        professional_position: "Administrator",
        hospital_centre_id: Hospitals::Centre.where(host_site: true).order(:name).pick(:id),
        last_activity_at: Time.current,
        role: :super_admin,
        additional_roles: [:prescriber, :hd_prescriber]
      )
    end
  end
end
