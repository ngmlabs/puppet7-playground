#!/bin/bash

/opt/puppetlabs/bin/puppet apply --test --environment=playground manifests/site.pp
