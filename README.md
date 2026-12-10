# Tailscale Buildpack for Heroku

This Buildpack adds configuration to connect a running heroku dyno to
your tailscale network.

Tailscale's [instructions for getting it working on
Heroku](https://tailscale.com/kb/1107/heroku/) are setup to work with a
Docker-based deployment in Heroku. This repo accomplishes those
same installation instructions in buildpack form in the event that you
are running your application on heroku in a non-Docker-based setup.

You'll still want to follow [Step
1](https://tailscale.com/kb/1107/heroku/#step-1-generate-an-auth-key-to-authenticate-your-heroku-apps)
of Tailscale's instructions (ie - create an auth token and install it in
your app's ENV vars as `TAILSCALE_AUTHKEY`).

Add this buildpack before your app's language buildpack, then redeploy:

```sh
heroku buildpacks:add --index 1 https://github.com/Home-Chef-Tech/heroku-buildpack-tailscale.git --app YOUR_APP
```

Supported stacks are Heroku-22 (Ubuntu 22.04), Heroku-24 (Ubuntu 24.04)
and Heroku-26 (Ubuntu 26.04). At build time, the buildpack downloads the
latest stable Tailscale package available for the stack's Ubuntu release
and architecture. This may differ from the latest upstream release.

Other ENV vars that can be set:
| var name | values | description |
|----------|--------|-----|
| `TAILSCALE_VERSION` | (default: unset), exact APT package version | Pin the build to a version available in Tailscale's stable repository for this stack. ALeaving this unset will install the latest available version |
| `DISABLE_TAILSCALE` | (default: unset), `false`, `true` | Prevents tailscale from starting on dyno boot. |
| `TAILSCALE_PROXY_PORT` | (default: 1055), any number | If you want / need to configure the internal port that tailscale uses for the SOCKS proxy it sets up. |
| `TAILSCALE_HOSTNAME` | (default: heroku-app), short text | Text label used to identify your heroku dynos in your tailscale dashboard |
| `TAILSCALE_EXTRA_ARGS` | (default: unset), short text | Additional arguments to the `tailscale up` command. Useful for passing `--accept-routes` or `--advertise-tags="tag:heroku-dyno"` if you're using an [OAuth token](https://tailscale.com/kb/1215/oauth-clients) vs. a personal access token |

If you're using an OAuth token, be sure to consult [the scopes documentation](https://tailscale.com/kb/1215/oauth-clients#scopes) and descriptions to determine what are the most appropriate scopes for your use case. For most use cases, you will _at least_ need the `devices` scope in order for your heroku dynos to register themselves as devices and read the list of other devices on your tailnet.

On dyno startup, if `DISABLE_TAILSCALE` is unset or equals `false`,
this buildpack starts `tailscaled` in
`userspace-networking` mode, which sets up a SOCKS5 proxy as well as an
outbound-http-proxy-listener on localhost:1055. This address is set in
the `ALL_PROXY`, `HTTP_PROXY` and `http_proxy` environment variables,
which is how most HTTP libraries pick up the proxy by default.

### Local development

From the repository root, run `./bin/build` to generate `heroku-<stack>.tgz`
archives containing the CLI and daemon for each supported stack using Docker.
Set `TAILSCALE_VERSION` to build a specific package version instead.
Heroku deployments run `bin/compile` directly and don't use these archives.

To exercise a build and dyno startup with Docker, set `TAILSCALE_AUTHKEY`
in your environment and run, for example, `STACK=24 ./bin/test`. Use `-C`
to clear the test build cache or `-d` to inspect the running container.
