class EcoVariable < ApplicationRecord
	include LocalizedAttributes

	belongs_to :eco_variable_group, optional: true
	has_many :eco_variables_species
end
