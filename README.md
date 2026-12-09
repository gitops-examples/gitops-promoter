**In-progress example of using the GitOps Promoter 0.49 which shipped 
with OpenShift GitOps 1.23 as Technical Preview.**

### Introduction

This is a demo of the GitOps Promoter, it is intended to be used with the Red Hat
Field Source Content demo item in the Red Hat Demo Platform (RHDP). This platform
is available to Red Hat employees and partners.

### Prerequisites

These are the prerequisite steps to complete prior to using the field

#### Fork this repository

You will need to fork this repository into your own organization, do this before moving on to
the next step of creating a GitHub Application.

#### Create GitHub Application

The demo will use a GitHub Application for the Promoter, Hydrator and Image Updater to authenticate,
create commits and manage PRs. For simplicity we will create a single GitHub Application however
it is recommended in production environments to have separate apps with granular permissions
for their individual needs.

Note that the GitHub Application name must be unique across all of GitHub, you can config a 
unique name, tested on Linux, with the following command.

```
$ echo "gitops-promoter-$(openssl rand -hex 3 | cut -c 1-5)"
gitops-promoter-7b9ed
```

1. In your organization's Settings, navigate to `GitHub Apps` under `Developer settings` in the left sidebar.

![Developer Settings](docs/img/developer-settings.png)

2. Create a new GitHub application with the following configuration: 

**name**: gitops-promoter-<unique suffix>
**homepage**: https://gitops-promoter.readthedocs.io or use the repository URL
**webhooks**: disable for now, we will come back to configure this once demo is installed in cluster
**repository permissions**:


| Action        | Permission        |
|---------------|-------------------|
| Checks        | Read and write    |
| Contents      | Read and write    |
| Pull requests	| Read and write    |

3. Confirm that "Enable only for this account` is checked at the bottom, this is the default
so it should already be set to this. We do this because we don't want to make the App
available in other Organizations in GitHub.

4. Click `Create` to create the App.

5. Note the App ID that is shown, you will need this information later.

6. Select Credentials and generate a new Key pair, this will download a pem file. In some
browsers this download may happen automatically with the file in your Downloads folder,
check there if you were not prompted to save the file.

7. [Optional] Add an avatar to the Application using the GitOps Promoter [icon](docs/img/promoter.png).

8. Install the newly created Application in your forked repository by clicking __Install App__.

![Install App](docs/img/install-app.png)

9. Click the __Install__ green button for the account, note there should only be one account available 
to select. but if there is multiple select the account that matches the Organization where 
you forked the repo.

10. Use the option __Only select repositories__ and select your forked repository.

![Select Repository](docs/img/select_repository].png)

11. Click _Install__ to install the Application.

12. In the URL of the installed application note that at the end of the URL in the browser
there is a string of digits as the last path in the URL. This is the installation ID for
the application, make a note of it as you will need it later.

13. Once all of the steps are completed you should have the following information:

* Application ID
* Installation ID
* Private key in a PEM file

#### Create Quay.io Repository

**Note**: Currently any repository can be used for this demo however in the future
additional gating will be added that leverages the Clair scanning in quay.io
to gate on CVEs.

1. Create a new repository in quay.io under your organization called `quarkus-petclinic`.

2. Create a robot account which will give you credentials to pull and push images
to the repository. Make a note of those credentials.

### Installation

### Update bootstrap/values.yaml

1. In your forked repo, update the values in bootstrap/values.yaml to reflect the
Quay.io repository as well as the GitHub App Id and Installation ID.

**Note**: If you made a mistake you can update these after the fact and then simply
sync the `field-content` Argo CD application after the fact.

#### Provision Cluster in RHDP

1. Select the [Field Sourced Content - Dedicated Cluster](https://catalog.demo.redhat.com/catalog/all?search=field+sourced+content&item=babylon-catalog-prod%2Fpublished.ocp-field-asset.prod) option in RHDP.

2. Set the following options in RHDP:

**Cloud Provider**: cnv
**Cluster Size**: sno
**OpenShift Version**: 4.22
**Existing GitOps Repo**: checked
**GitOps Repo**: https://github.com/**{organization}**/gitops-promoter (Replace organization with the org where you forked the repo)
**GitOps Revision**: main
**GitOps Path**: bootstrap

4. Once the provisioning is complete, log into the cluster using the `oc` command

#### Provision Secrets

The demo uses External Secrets to provide the needed secrets, however rather
then deploy vault it simply leverages the Kubernetes provider to access secrets in the
`secrets` namespace which we will make available.

1. Export your secrets, replace the values with your values:

```
export githubPrivateKey=<path-to-pem-file>
export quayUsername=<quay_username>
export quayPassword=<quay_password>
```

2. Run the batch file `create-secrets.sh` in the root of the repo. This will create a 
secret with your exported values in the `secrets` namespace and trigger the various 
ExternalSecrets to update themselves. If you make a mistake or need to change a value, 
simply export the values and run the batch file again.
