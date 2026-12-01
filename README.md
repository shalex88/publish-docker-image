# Publish docker image

## Create

```sh
./publish-docker-image.sh <source_dir> <username>/<repository>:<tag>
```

## Extract

```sh
docker run --rm -v <target_dir>:/output <username>/<repository>:<tag>
sudo chown -R "$(id -u):$(id -g)" <target_dir>
```