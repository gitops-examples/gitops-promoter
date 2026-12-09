if [ -z "${githubPrivateKey}" ]; then
    echo "The githubPrivateKey variable must be exported before running this script"
    exit 1
fi

if [ -z "${quayUsername}" ] || [ -z "${quayPassword}" ]; then
    echo "The quayUsername and quayPassword variables must be exported before running this script"
    exit 1
fi

oc adm new-project secrets

oc create secret generic github --from-file=githubAppPrivateKey=${githubPrivateKey} -n secrets

# Pull/push secret for quay.io, consumed by the docker-config ExternalSecret
oc create secret docker-registry docker-config \
    --docker-server=quay.io \
    --docker-username="${quayUsername}" \
    --docker-password="${quayPassword}" \
    --namespace=secrets \
    --dry-run=client -o yaml | oc apply -f - -n secrets

