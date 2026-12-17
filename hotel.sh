#!/bin/bash

# Hotel Staff

RG="rg-floor-mariam"
ST="storeroommariam"
DOMAIN="legendma84gmail.onmicrosoft.com"

FLOOR=$(az group show -n "$RG" --query id -o tsv)

STOREROOM=$(az storage account show -n "$ST" -g "$RG" --query id -o tsv)

FRIDGE="${STOREROOM}/blobServices/default/containers/fridge"

az ad user create --display-name "Hotel Manager" --user-principal-name "manager@$DOMAIN" --password "$PW" --force-change-password-next-sign-in true
az ad user create --display-name "Pet Sitter" --user-principal-name "sitter@$DOMAIN" --password "$PW" --force-change-password-next-sign-in true
az ad user create --display-name "Food Inspector" --user-principal-name "inspector@$DOMAIN" --password "$PW" --force-change-password-next-sign-in true

az ad group create --display-name "fridge-team" --mail-nickname "fridge-team"

az role assignment create --assignee "manager@$DOMAIN" --role "Contributor" --scope "$FLOOR"

az role assignment create --assignee "sitter@$DOMAIN" --role "Reader" --scope "$STOREROOM"

az role assignment create --assignee "inspector@$DOMAIN" --role "Reader" --scope "$STOREROOM"

az role assignment create --assignee "inspector@$DOMAIN" --role "Storage Blob Data Reader" --scope "$FRIDGE"

FRIDGE_TEAM=$(az ad group show --group "fridge-team" --query id -o tsv)

SITTER_ID=$(az ad user show --id "sitter@$DOMAIN" --query id -o tsv)

az ad group member add --group "$FRIDGE_TEAM" --member-id "$SITTER_ID"

az role assignment create --assignee-object-id "$FRIDGE_TEAM" --assignee-principal-type Group --role "Storage Blob Data Contributor" --scope "$FRIDGE"
