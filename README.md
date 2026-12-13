# td (Treasure Data Client) on Docker

[![Docker プル数](https://img.shields.io/docker/pulls/genzouw/td.svg?style=for-the-badge)](https://hub.docker.com/r/genzouw/td/)
[![Docker イメージバージョン](https://img.shields.io/docker/v/genzouw/td?sort=semver&style=for-the-badge)](https://hub.docker.com/r/genzouw/td/tags)
[![Docker イメージサイズ](https://img.shields.io/docker/image-size/genzouw/td/latest?style=for-the-badge)](https://hub.docker.com/r/genzouw/td/tags)

## Description

This is a Docker image wrapping the command line client tool `td` of" Treasure Data ".
Ruby installation, Gem installation, authentication information, etc. can all be managed by Docker container.

_Please contact me anytime if you have a problem or request! My information is posted at the bottom of this document._

## Requirements

All you need is one.

- [Docker](https://www.docker.com/)

## Installation

**You do not need to install !**

## Usage

Credentials are stored in a named volume, **td-credentials**.
Every command below runs with `--rm`, so no stopped container is left behind.

`-e TD_CONFIG_PATH=/home/td/.td/td.conf` tells `td` to read and write its configuration file in that volume.
Without it, an image that runs as `root` writes the file to `/root/.td`, and the file is lost when the container is removed.

Authenticate with your email address and password.
`-it` is required because `td` prompts for them:

```bash
$ docker run --rm -it -v td-credentials:/home/td/.td -e TD_CONFIG_PATH=/home/td/.td/td.conf genzouw/td account
Enter your Treasure Data credentials. ...
Email:
```

OR authenticate with an API key (for example, if you sign in with Google SSO).
Read the key into a shell variable first, so that the key itself is not saved in your shell history.
After running `read`, paste the API key and press Enter:

```bash
$ read -rs TD_APIKEY
$ docker run --rm -v td-credentials:/home/td/.td -e TD_CONFIG_PATH=/home/td/.td/td.conf genzouw/td apikey:set "$TD_APIKEY"
API key is set.
Use 'td db:create <db_name>' to create a database.
$ unset TD_APIKEY
```

While `apikey:set` is running, the key is visible to anyone on the host who can run `ps` or `docker inspect`.
`--rm` removes the container, and the key with it, when the command exits.

To list databases using these credentials, mount the same volume:

```bash
# Execute (ex: `db:list`)
$ docker run --rm -v td-credentials:/home/td/.td -e TD_CONFIG_PATH=/home/td/.td/td.conf genzouw/td db:list
+--------------------+------------+
| Name               | Count      |
+--------------------+------------+
| sample_datasets    | 0          |
| information_schema | 0          |
| genzouw_db         | 1153098416 |
+--------------------+------------+
3 rows in set
```

**I recommend that you set the following alias in `~/.*rc`.**

```bash
alias td='docker run --rm -v td-credentials:/home/td/.td -e TD_CONFIG_PATH=/home/td/.td/td.conf genzouw/td'
```

The alias does not include `-it`, so that `td` can be used in pipes.
Run `account` with the full `docker run --rm -it ...` command shown above.

### Migrating from the td-config container

Earlier versions of this README stored credentials in the volume of a stopped container named **td-config**, mounted at `/root/.td`.
That container also keeps the API key in its configuration if you ran `apikey:set` with it.
Copy the credentials into the **td-credentials** volume, and check that `apikey:show` prints your API key:

```bash
$ docker run --rm --volumes-from td-config -v td-credentials:/home/td/.td busybox \
    sh -c 'cp /root/.td/td.conf /home/td/.td/td.conf && chown -R 1000:1000 /home/td/.td'
$ docker run --rm -v td-credentials:/home/td/.td -e TD_CONFIG_PATH=/home/td/.td/td.conf genzouw/td apikey:show
```

After `apikey:show` prints your API key, remove the old container together with its volume.
`docker rm -v` cannot be undone, so do not run it if the copy failed:

```bash
docker rm -v td-config
```

Replace `--volumes-from td-config` in your aliases and scripts with `-v td-credentials:/home/td/.td -e TD_CONFIG_PATH=/home/td/.td/td.conf`.

Images built from the current `Dockerfile` run as the `td` user (UID 1000).
If the **td-credentials** volume was written by an image that runs as `root`, change its owner once so that `td` can update the file:

```bash
docker run --rm -v td-credentials:/home/td/.td busybox chown -R 1000:1000 /home/td/.td
```

## License

This software is released under the MIT License, see LICENSE.

## Help

Got a question ?

File a [GitHub issue](https://github.com/genzouw/td/issues), send an email to [genzouw@gmail.com](mailto:genzouw@gmail.com) or tweet to [@genzouw](https://twitter.com/genzouw) on Twitter.

## Author Information

[genzouw](https://genzouw.com)

- Twitter: [@genzouw](https://twitter.com/genzouw)
- Facebook: [genzouw](https://www.facebook.com/genzouw)
- LinkedIn: [genzouw](https://www.linkedin.com/in/genzouw/)
- Gmail: [genzouw@gmail.com](mailto:genzouw@gmail.com)
