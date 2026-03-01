# Test on an existing setup

## prepare environment

```
ln -s "${PWD}" /etc/puppetlabs/code/environments/playground
```

## run puppet

```
# from the project folder
./run.sh
```

## cleanup

```
rm -f /etc/puppetlabs/code/environments/playground
```


# Test in a local container

When testing in a local container you will, most probably, want a container with systemd-enabled (please, pleaaase don't use this in production)

## run the container

```
docker run -d --privileged -v "${PWD}":/etc/puppetlabs/code/environments/playground --name puppet-playground almalinux/9-init
```

## open a shell in the container

```
docker exec -ti puppet-playground bash
```

## install puppet

```
yum install -y http://yum.puppetlabs.com/puppet-release-el-9.noarch.rpm
yum install -y puppet-agent
```

## run puppet

```
cd /etc/puppetlabs/code/environments/playground
./run.sh
```

## cleanup

```
docker stop puppet-playground
docker rm puppet-playground
```

# Miscellaneous

## install a module

```
/opt/puppetlabs/bin/puppet module install --environment playground <module-name>
```
