package test

import rego.v1

# Test to see what data is loaded
company_count := count(data.company.company.identities) if {
    data.company.company.identities
}

identitytype_count := count(data.identitytype.identitytype.identities) if {
    data.identitytype.identitytype.identities
}

# Sample first 5 companies
sample_companies := array.slice(data.company.company.identities, 0, 5) if {
    count(data.company.company.identities) > 0
}

# Sample first 5 identity types
sample_identitytypes := array.slice(data.identitytype.identitytype.identities, 0, 5) if {
    count(data.identitytype.identitytype.identities) > 0
}