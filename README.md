# OPA Identity Filter Test Setup

This project demonstrates using Open Policy Agent (OPA) to filter identity data based on dynamic conditions with large datasets (~200MB each).

## 📁 Project Structure

```
OPA/
├── data/                          # Generated data files (created by generate_data.py)
│   ├── company.json              # ~200MB - Identity records with company info
│   └── identitytype.json         # ~200MB - Identity records with type info
├── policies/                      # OPA Rego policies
│   └── filter_identities.rego    # Main filtering policy (OPA v1 compliant)
├── generate_data.py              # Script to generate test data
├── input.json                    # Sample input with filter conditions
├── run_opa_test.bat             # Windows batch script to run OPA
├── run_opa_test.sh              # Linux/Mac shell script to run OPA
└── README.md                     # This file
```

## 🚀 Quick Start

### Prerequisites

1. **Python 3.7+** - For generating test data
2. **OPA (Open Policy Agent)** - For policy evaluation

### Installing OPA

#### Windows
```bash
# Download OPA
curl -L -o opa.exe https://openpolicyagent.org/downloads/latest/opa_windows_amd64.exe

# Add to PATH or place in OPA directory
```

#### Linux/Mac
```bash
curl -L -o opa https://openpolicyagent.org/downloads/latest/opa_linux_amd64
chmod +x opa
sudo mv opa /usr/local/bin/
```

Verify installation:
```bash
opa version
```

### Step 1: Generate Test Data

Generate the ~200MB data files:

```bash
cd OPA
python generate_data.py
```

This will create:
- `data/company.json` - ~3.5 million identity records with company information
- `data/identitytype.json` - ~3.5 million identity records with identity type information

**Note:** Generation may take 2-5 minutes depending on your system.

### Step 2: Run OPA Evaluation

#### Windows
```bash
run_opa_test.bat
```

#### Linux/Mac
```bash
chmod +x run_opa_test.sh
./run_opa_test.sh
```

Or manually:
```bash
opa eval \
    --data policies/filter_identities.rego \
    --data data/company.json \
    --data data/identitytype.json \
    --input input.json \
    "data.identities.result" \
    --format pretty
```

## 📋 How It Works

### Data Structure

**company.json:**
```json
{
  "company": {
    "identities": [
      {"id": 1, "acc_id": 2, "company": "Tata"},
      {"id": 5, "acc_id": 6, "company": "Tata"},
      {"id": 4, "acc_id": 4, "company": "Birla"}
    ]
  }
}
```

**identitytype.json:**
```json
{
  "identitytype": {
    "identities": [
      {"id": 1, "acc_id": 2, "iden_type": "Employee"},
      {"id": 4, "acc_id": 4, "iden_type": "Supplier"},
      {"id": 5, "acc_id": 6, "iden_type": "Supplier"}
    ]
  }
}
```

### Input Conditions

The `input.json` file defines filtering conditions:

```json
{
  "Conditions": [
    [
      {
        "Attribute": "company",
        "operator": "=",
        "Values": "Tata",
        "ValueType": "String"
      }
    ],
    [
      {
        "Attribute": "iden_type",
        "operator": "=",
        "Values": "Employee",
        "ValueType": "String"
      }
    ]
  ]
}
```

**Logic:**
- Outer array = AND logic between condition groups
- Inner array = OR logic within a group
- In this example: `company = "Tata" AND iden_type = "Employee"`

### Expected Output

For the sample input, the output will be identities matching both conditions:

```json
[
  {
    "id": 1,
    "acc_id": 2,
    "company": "Tata",
    "iden_type": "Employee"
  }
]
```

## 🔧 Customizing Conditions

### Supported Operators

The Rego policy supports the following operators:
- `=` - Equals
- `!=` - Not equals
- `>` - Greater than
- `<` - Less than
- `>=` - Greater than or equal
- `<=` - Less than or equal
- `contains` - String contains

### Example: Multiple Conditions

```json
{
  "Conditions": [
    [
      {
        "Attribute": "company",
        "operator": "=",
        "Values": "Tata",
        "ValueType": "String"
      },
      {
        "Attribute": "company",
        "operator": "=",
        "Values": "Birla",
        "ValueType": "String"
      }
    ],
    [
      {
        "Attribute": "iden_type",
        "operator": "=",
        "Values": "Employee",
        "ValueType": "String"
      }
    ]
  ]
}
```

This means: `(company = "Tata" OR company = "Birla") AND iden_type = "Employee"`

## 📊 Performance Considerations

### Large Dataset Handling

With ~200MB files (~3.5M records each):
- **Memory Usage:** OPA loads all data into memory. Expect 500MB-1GB RAM usage.
- **Evaluation Time:** First run may take 30-60 seconds to load data. Subsequent evaluations are faster.
- **Optimization:** For production, consider:
  - Indexing strategies
  - Partial evaluation
  - Streaming data processing
  - Database integration instead of JSON files

### Tips for Better Performance

1. **Use OPA Server Mode:**
   ```bash
   opa run --server --addr localhost:8181 \
       policies/filter_identities.rego \
       data/company.json \
       data/identitytype.json
   ```

2. **Query via REST API:**
   ```bash
   curl -X POST http://localhost:8181/v1/data/identities/result \
       -H "Content-Type: application/json" \
       -d @input.json
   ```

## 🧪 Testing with Smaller Datasets

To test with smaller datasets, modify `generate_data.py`:

```python
# Change target_size_mb parameter
company_count = generate_company_data(10)  # 10MB instead of 200MB
identitytype_count = generate_identitytype_data(10)
```

## 📝 Rego Policy Details

The policy (`filter_identities.rego`) is OPA v1 compliant and includes:

- **Package:** `identities`
- **Main Rule:** `result` - Returns filtered identities
- **Helper Functions:**
  - `matches_all_groups` - AND logic between condition groups
  - `matches_condition_group` - OR logic within groups
  - `matches_condition` - Individual condition matching
  - `apply_operator` - Operator evaluation
  - `merge_identity` - Combines data from both sources

## 🐛 Troubleshooting

### OPA Not Found
```
ERROR: OPA is not installed or not in PATH
```
**Solution:** Install OPA and ensure it's in your system PATH.

### Data Files Not Found
```
ERROR: data/company.json not found
```
**Solution:** Run `python generate_data.py` first.

### Out of Memory
```
OPA evaluation failed with memory error
```
**Solution:** 
- Reduce dataset size in `generate_data.py`
- Increase available RAM
- Use OPA server mode with streaming

### Slow Performance
**Solution:**
- Use OPA server mode for repeated queries
- Consider indexing or database solutions for production
- Optimize Rego policy with partial evaluation

## 📚 Additional Resources

- [OPA Documentation](https://www.openpolicyagent.org/docs/latest/)
- [Rego Language Guide](https://www.openpolicyagent.org/docs/latest/policy-language/)
- [OPA Performance Tips](https://www.openpolicyagent.org/docs/latest/policy-performance/)