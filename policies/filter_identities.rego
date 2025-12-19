package identities

import rego.v1

# Default result is empty array
default result := []

# Main rule to filter identities based on conditions
result := filtered_identities if {
	# Get all conditions from input
	conditions := input.Conditions
	
	# Load data from both sources
	company_data := data.company.identities
	identitytype_data := data.identitytype.identities
	
	# Create lookup maps for efficient joining
	company_map := {identity.id: identity | some identity in company_data}
	identitytype_map := {identity.id: identity | some identity in identitytype_data}
	
	# Get all unique IDs from both datasets
	all_ids := {id | some id in object.keys(company_map)} | {id | some id in object.keys(identitytype_map)}
	
	# Filter identities that match all condition groups
	filtered_identities := [merged_identity |
		some id in all_ids
		company_identity := company_map[id]
		identitytype_identity := identitytype_map[id]
		
		# Check if this identity matches all condition groups (AND logic between groups)
		matches_all_groups(company_identity, identitytype_identity, conditions)
		
		# Merge the identity data
		merged_identity := merge_identity(company_identity, identitytype_identity)
	]
}

# Helper function to check if identity matches all condition groups
matches_all_groups(company_identity, identitytype_identity, conditions) if {
	# All condition groups must match (AND logic)
	every condition_group in conditions {
		matches_condition_group(company_identity, identitytype_identity, condition_group)
	}
}

# Helper function to check if identity matches a condition group
matches_condition_group(company_identity, identitytype_identity, condition_group) if {
	# At least one condition in the group must match (OR logic within group)
	some condition in condition_group
	matches_condition(company_identity, identitytype_identity, condition)
}

# Helper function to check if identity matches a single condition
matches_condition(company_identity, identitytype_identity, condition) if {
	attribute := condition.Attribute
	operator := condition.operator
	value := condition.Values
	
	# Get the actual value from the appropriate identity object
	actual_value := get_attribute_value(company_identity, identitytype_identity, attribute)
	
	# Apply the operator
	apply_operator(actual_value, operator, value)
}

# Helper function to get attribute value from the correct identity object
get_attribute_value(company_identity, identitytype_identity, attribute) := value if {
	attribute == "company"
	value := company_identity.company
}

get_attribute_value(company_identity, identitytype_identity, attribute) := value if {
	attribute == "iden_type"
	value := identitytype_identity.iden_type
}

get_attribute_value(company_identity, identitytype_identity, attribute) := value if {
	attribute == "id"
	value := company_identity.id
}

get_attribute_value(company_identity, identitytype_identity, attribute) := value if {
	attribute == "acc_id"
	value := company_identity.acc_id
}

# Helper function to apply operators
apply_operator(actual, "=", expected) if {
	actual == expected
}

apply_operator(actual, "!=", expected) if {
	actual != expected
}

apply_operator(actual, ">", expected) if {
	actual > expected
}

apply_operator(actual, "<", expected) if {
	actual < expected
}

apply_operator(actual, ">=", expected) if {
	actual >= expected
}

apply_operator(actual, "<=", expected) if {
	actual <= expected
}

apply_operator(actual, "contains", expected) if {
	contains(actual, expected)
}

# Helper function to merge identity data from both sources
merge_identity(company_identity, identitytype_identity) := merged if {
	merged := object.union(company_identity, identitytype_identity)
}