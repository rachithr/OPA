package debug

import rego.v1

# Check if data is loaded
has_company_data if {
    data.company
}

has_identitytype_data if {
    data.identitytype
}

# Get structure
company_structure := object.keys(data.company) if {
    data.company
}

identitytype_structure := object.keys(data.identitytype) if {
    data.identitytype
}

# Count records
company_count := count(data.company.company.identities) if {
    data.company.company.identities
}

identitytype_count := count(data.identitytype.identitytype.identities) if {
    data.identitytype.identitytype.identities
}

# Get first record from each
first_company := data.company.company.identities[0] if {
    count(data.company.company.identities) > 0
}

first_identitytype := data.identitytype.identitytype.identities[0] if {
    count(data.identitytype.identitytype.identities) > 0
}

# Check input
input_conditions := input.Conditions if {
    input.Conditions
}