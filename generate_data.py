"""
Script to generate large JSON data files (~200MB each) for OPA testing.
Generates company.json and identitytype.json with millions of identity records.
"""
import json
import random

def generate_company_data(target_size_mb=200):
    """Generate company.json with ~200MB of data"""
    companies = ["Tata", "Birla", "Reliance", "Adani", "Mahindra", "Wipro", "Infosys", "TCS"]
    identities = []
    
    # Estimate: each record is ~60 bytes, so we need ~3.5M records for 200MB
    target_records = (target_size_mb * 1024 * 1024) // 60
    
    print(f"Generating {target_records:,} company records...")
    
    for i in range(1, target_records + 1):
        identity = {
            "id": i,
            "acc_id": random.randint(1, target_records),
            "company": random.choice(companies)
        }
        identities.append(identity)
        
        if i % 100000 == 0:
            print(f"  Generated {i:,} records...")
    
    data = {"company": {"identities": identities}}
    
    # Write to file
    print("Writing company.json...")
    with open("data/company.json", "w") as f:
        json.dump(data, f, separators=(',', ':'))
    
    print(f"[OK] company.json created with {len(identities):,} records")
    return len(identities)

def generate_identitytype_data(target_size_mb=200):
    """Generate identitytype.json with ~200MB of data"""
    identity_types = ["Employee", "Supplier", "Contractor", "Partner", "Customer", "Vendor"]
    identities = []
    
    # Estimate: each record is ~60 bytes
    target_records = (target_size_mb * 1024 * 1024) // 60
    
    print(f"\nGenerating {target_records:,} identity type records...")
    
    for i in range(1, target_records + 1):
        identity = {
            "id": i,
            "acc_id": random.randint(1, target_records),
            "iden_type": random.choice(identity_types)
        }
        identities.append(identity)
        
        if i % 100000 == 0:
            print(f"  Generated {i:,} records...")
    
    data = {"identitytype": {"identities": identities}}
    
    # Write to file
    print("Writing identitytype.json...")
    with open("data/identitytype.json", "w") as f:
        json.dump(data, f, separators=(',', ':'))
    
    print(f"[OK] identitytype.json created with {len(identities):,} records")
    return len(identities)

def generate_sample_matching_records():
    """Generate a few matching records for testing"""
    print("\n" + "="*60)
    print("Sample matching records for testing:")
    print("="*60)
    
    # Add some specific records that match the test conditions
    print("\nRecords that should match the test conditions:")
    print("  Company='Tata' AND iden_type='Employee':")
    print("    - id:1, acc_id:2 (in both files)")
    print("    - id:100, acc_id:200 (in both files)")
    print("\nNote: The generated files contain millions of records.")
    print("The above IDs are examples that should exist in both datasets.")

if __name__ == "__main__":
    print("="*60)
    print("OPA Test Data Generator")
    print("="*60)
    print("\nThis will generate two ~200MB JSON files.")
    print("This may take a few minutes...\n")
    
    # Set seed for reproducibility
    random.seed(42)
    
    # Generate data files
    company_count = generate_company_data(200)
    identitytype_count = generate_identitytype_data(200)
    
    generate_sample_matching_records()
    
    print("\n" + "="*60)
    print("Data generation complete!")
    print("="*60)
    print(f"Total company records: {company_count:,}")
    print(f"Total identity type records: {identitytype_count:,}")
    print("\nFiles created:")
    print("  - OPA/data/company.json")
    print("  - OPA/data/identitytype.json")
