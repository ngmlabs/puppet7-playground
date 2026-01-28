# prepare environment

```
ln -s "${PWD}" /etc/puppetlabs/code/environments/playground
```

# cleanup

```
rm -f /etc/puppetlabs/code/environments/playground
```

# install a module

```
/opt/puppetlabs/bin/puppet module install <module-name> --environment playground
```
