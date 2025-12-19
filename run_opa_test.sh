#!/bin/bash
# Shell script to run OPA evaluation with the generated data

echo "========================================"
echo "OPA Identity Filter Test"
echo "========================================"
echo ""

# Check if OPA is installed
if ! command -v opa &> /dev/null; then
    echo "ERROR: OPA is not installed or not in PATH"
    echo ""
    echo "Please install OPA from: https://www.openpolicyagent.org/docs/latest/#running-opa"
    echo ""
    echo "For Linux/Mac:"
    echo "  curl -L -o opa https://openpolicyagent.org/downloads/latest/opa_linux_amd64"
    echo "  chmod +x opa"
    echo "  sudo mv opa /usr/local/bin/"
    echo ""
    exit 1
fi

echo "OPA found:"
opa version
echo ""

# Check if data files exist
if [ ! -f "data/company.json" ]; then
    echo "ERROR: data/company.json not found"
    echo "Please run: python generate_data.py"
    echo ""
    exit 1
fi

if [ ! -f "data/identitytype.json" ]; then
    echo "ERROR: data/identitytype.json not found"
    echo "Please run: python generate_data.py"
    echo ""
    exit 1
fi

echo "Data files found."
echo ""
echo "Running OPA evaluation..."
echo "This may take a while with large datasets..."
echo ""

# Run OPA eval command
opa eval \
    --data policies/filter_identities.rego \
    --data data/company.json \
    --data data/identitytype.json \
    --input input.json \
    "data.identities.result" \
    --format pretty

echo ""
echo "========================================"
echo "Evaluation complete!"
echo "========================================"
echo ""