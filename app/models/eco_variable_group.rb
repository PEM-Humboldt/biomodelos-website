class EcoVariableGroup < ApplicationRecord
	include LocalizedAttributes

	belongs_to :parent, class_name: "EcoVariableGroup", optional: true
	has_many :children, -> { order(:code) }, class_name: "EcoVariableGroup", foreign_key: :parent_id
	has_many :eco_variables, -> { order(:code) }

	scope :roots, -> { where(parent_id: nil).order(:code) }
end
