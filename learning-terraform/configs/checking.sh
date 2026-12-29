#!/bin/bash

# Wait until the first control plane node is Ready, which requires a working
# pod network (Calico).

TIMEOUT="600s"

echo "Waiting for the nodes to become Ready (timeout: ${TIMEOUT})..."
if ! kubectl wait --for=condition=Ready nodes --all --timeout="${TIMEOUT}"; then
    echo "The nodes are not Ready, current state of the pods:" >&2
    kubectl get pods --all-namespaces >&2
    exit 1
fi
