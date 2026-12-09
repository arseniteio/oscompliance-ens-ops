# Gaps in the product repositories

Found while building these playbooks against release 2.1.0. Each gap lists the workaround here, if any. Remove an entry when the release that fixes it is the oldest in `osc_tested_releases`.

## oscompliance-ens-wazuh

| Gap | Effect | Workaround here |
|---|---|---|
| `install.sh uninstall` ends with `augenrules --load` under `set -e` | Exits 1 on hosts where auditd does not run, after removing everything | `osc_uninstall` judges by what is left on the host |
| The binaries have no `-version` flag, although the version is linked in | The installed release can only be told by hashing binaries | Discovery compares SHA-256 with the package and keeps a release marker |
| The engine unit fixes `-wazuh-api=https://127.0.0.1:55000`, the API certificate path and server name `localhost`, and `-interval=15m` | The engine must run on the master with the default API settings | None. Inventories with another layout are not supported |
| `install.sh` keeps no copy of the engine, rules or `ossec.conf` before replacing them | No rollback from the installer | `osc_backup` before every change |
| `install.sh` reads the plugin from the power-ens-wazuh release with the same version number | Both repositories must publish every version | `osc_release` fails early when an asset is missing |
| No ISM policy or index template for `oscompliance-*` | Verdict indices grow without limit | None yet. A retention role needs the retention the audit requires |
| `install.ps1` fixes the GitHub URL and the Wazuh agent folder | No mirror and no custom agent folder on Windows | The playbooks always pass `-Source` with a verified package |
| Docs download `oscompliance-ens-$v-…` and `power-ens-$v-…`; the assets are `oscompliance-ens-wazuh-…` and `power-ens-wazuh-…` | Manual installs following the docs fail | Not affected |
| Docs check rule IDs with `11900[0-6]`; the rules use up to 119008 | A clash on 119007 or 119008 is missed by hand | Preflight checks 119000 to 119009 |
| `docs/en/security.md` says no rule is above level 3; 119006 and 119008 are level 10 | Misleading | None |
| `engine-users.sh` and the health checks use `curl -k` against the Wazuh API | No certificate check on the API | None |
| The `malware` collector reads ClamAV settings only from the Debian paths `/etc/clamav/clamd.conf` and `/etc/clamav/freshclam.conf` | On Rocky 9 (`/etc/clamd.d/scan.conf`, `/etc/freshclam.conf`) op.exp.6 EV-03 and EV-04 report `LogSyslog` missing although it is set | None |
| The agent loads its audit watches (`oscompliance_*` keys) only at runtime, from the `audit` collector, and writes no `rules.d` file. Nothing reloads them at boot | After a reboot the watches are missing until the collector loads them again. On 2026-12-09 a full run right after rebooting osc-agent1 left them missing (53 of 116 rules); `oscompliance-agent -collect audit` loaded them | None. Run `oscompliance-agent -collect audit` after a reboot |

## oscompliance-ens-wazuh: verdicts

Found while measuring an all-in-one Wazuh 4.14.8 with Ubuntu 24.04, Debian 12 and Rocky 9 agents at category ALTO, release 2.1.0.

| Control | Evidence | Gap | Effect | Workaround here |
|---|---|---|---|---|
| op.exp.8 | EV-09 | `catalog/wazuh/engine-role.json` grants neither `cluster:admin/repository/get` nor `cluster:admin/snapshot/get`, and the engine calls `GET /_snapshot/_all` | Always NOT_EVALUABLE by COLLECTION with HTTP 403 | None. Patching the role by hand is undone by `engine-users.sh` |
| op.exp.8 | EV-03 | Counts only alerts in the rule group `audit` (CONFIG_CHANGE and AVC records without `success` or `auid`), leaves out rule 119004 of the product, and requires 100 % | Requirement 8.1 never complies | None |
| op.exp.7, op.exp.9, op.exp.3 | op.exp.7 EV-02 to EV-09 and EV-12, op.exp.9 all, op.exp.3 EV-07 | An empty incident register (op.exp.7 P-13) counts as not set, and there is no way to declare "no incidents" | An organisation without incidents cannot evidence these requirements | None |
| op.acc.6 | EV-06 | An empty P-12 counts as not set, although the docs say that no row means COMPLIANT | Requirements 6.5 and 6.6 stay not evidenced | None |
| op.acc.6 | EV-12 | `sshd -T` on Debian 12 (OpenSSH 9.2p1) does not print `debianbanner`. When the key is missing, the judge assumes the Debian banner is on because the version string says Debian | `sshd:version_distribucion` is reported with `DebianBanner no` set, although the server sends only `OpenSSH_9.2p1` (checked from osc-ctl on 2026-12-09) | None |
| op.acc.1 | EV-04 | Without declared departures (P-09) and without account expiry dates the evidence is NOT_EVALUABLE by CONFIGURATION | Requirement 1.4 is never evidenced in an organisation without departures | None |
| op.acc.1 | EV-06 | Ignores sudo granted to a named user in sudoers; it only looks at members of privileged groups | Reports "0 members of privileged groups" while a user has `NOPASSWD: ALL` | None |
| op.acc.1 | EV-01 | Counts `nobody` (UID 65534) as a person | Misleading reason | None |
| op.acc.2 | EV-05 | The docs say UID 0 is left out, but the code adds every account whose group is `root` (on RHEL also sync, shutdown, halt and operator) | They must be declared as privileged | None |
| op.acc.3 | r1.2 | The agent's own `auditctl` runs from cron have no login UID and are attributed to `root` as a person doing audit tasks | The product's own activity counts against segregation of duties | None |
| op.acc.3 | r2.1, r3.1 | The English reason reads "Exigible en . Para MEDIO y ALTO…": Spanish text with an empty level list | Unreadable reason | None |
| op.acc.4 | EV-01 | Every chain that accepts by default (OUTPUT, the nat chains of lima) is the same `cortafuegos` resource as having no firewall | Authorising one hides the other | None |
| op.acc.4 | EV-02 | Compares sudoers rules as literal text: `NOPASSWD:ALL` and `NOPASSWD: ALL`, or `(ALL)` and `(ALL:ALL)`, do not match | Equivalent rules fail | Declare the exact text of each host |
| op.acc.2, op.acc.4 | — | The audit rules with key `oscompliance_perm` filter on `auid>=1000` | Changes by administrators with a lower UID are not seen | None |
| op.exp.3, op.exp.4 | op.exp.3 EV-06, op.exp.4 EV-01 and EV-02 | Wazuh does not keep the vulnerabilities of the manager in its state index | Always NOT_EVALUABLE by COLLECTION on the manager; op.exp.4 tops at 60 % there | None |
| op.exp.3, op.exp.4 | op.exp.3 EV-03, op.exp.4 EV-03, EV-04 and EV-07 | Wazuh does not decode dnf or yum transactions and the collector reads only the apt history | On RHEL machines op.exp.4 tops at 20 % | None |
| op.exp.5 | EV-01 | On machines without apt history it reports COMPLIANT with "0 changes" instead of NOT_EVALUABLE (no `Manager == "none"` check in `opexp5/judge.go`) | Changes on RHEL machines are invisible except for FIM | None |
| op.exp.4, op.exp.5 | op.exp.4 EV-09, op.exp.5 EV-07 and EV-09 | P-07 accepts `hipervisor` and `backup`, but the judges only count LVM, ZFS and Btrfs snapshots on the machine | Virtual machines with hypervisor snapshots cannot comply | None |
| op.exp.4 | EV-06 | Uses the dpkg Maintainer field as the vendor | Packages whose maintainer is a person rather than a vendor cannot be matched to an advisory source | None |
| op.exp.4, op.exp.5 | op.exp.4 EV-08, op.exp.5 EV-05 | A pre-production machine inside the ENS scope needs its own pair and fails itself; this is not documented | Pre-production machines must stay outside the scope | None |
| op.exp.2, op.exp.3, op.acc.2, op.acc.3 | — | The `linux` template only knows Ubuntu: CIS policies, systemd unit names, apt/dpkg indicators, and an x86_64 setuid path; there is no Debian or RHEL template | Debian and Rocky machines fail until every value is set per machine | Values set per machine |
| op.exp.2 | EV-03 | The manager template declares `wazuh_apid \| 55000`, but the API process is `python3`; `node \| 443` of the dashboard is missing | The manager fails with the template values | Values set per machine |
| op.exp.2 | EV-03 | Socket-activated listeners are attributed to `systemd` | The template value `sshd \| 22` fails on every Ubuntu 24.04 | Declare `systemd \| 22` |
| op.exp.3 | EV-04 | The manager template lacks `filebeat.service` and the product's own `oscompliance-engine.service`; unit names compare case-sensitively although the docs say lists ignore case | The manager fails with the template values | Values set per machine |
| op.exp.6 | EV-04 | COMPLIANT when no ClamAV is installed, although the docs say NOT_EVALUABLE | Passes without proof | None |
| op.exp.6 | r4.1 | Requires the VirusTotal integration, a cloud service without ENS conformity | Conflicts with op.nub.1 for organisations that use no cloud service | None |
| op.exp.8 | EV-06 | Compares the IPs chrony reports with the host names timesyncd reports | A host name in P-05 never matches a chrony machine | Declare IPs |
| op.exp.8 | EV-10 | `propias` passes with the product's own rule file | Passes without own rules | Not declared |
| op.exp.10 | EV-02 | The manager template omits the certificate folders of the indexer, the dashboard and Filebeat, and expects `root:wazuh` for `sslmanager.key` | The manager fails with the template values | Values set per machine |
| op.exp.10 | P-03, EV-09, EV-11 | P-03 matches algorithms by substring; EV-09 and EV-11 check that scripts exist, not that they work | Weak checks | None |
| op.mon.2 | EV-03 | With op.exp.7 P-13 not set it returns COMPLIANT (zero incidents) instead of NOT_EVALUABLE | Passes without proof | None |
| op.mon.3 | EV-07 | Wazuh's bundled `malicious-ioc` lists satisfy "changed within P-11 days" after any package upgrade | A product list can pass as a cyber-surveillance feed | Not declared |
| op.cont.3 | EV-01 to EV-05 | Every reason names only P-01, hiding P-04 and P-07; the docs say a test without monitoring records is NOT_EVALUABLE, the code returns an EVIDENCE gap | Incomplete reasons; doc and code disagree | None |
| mp.eq.4 | EV-04 | Requirement 4.2 (wiping storage) depends on device syslog, and an empty P-04 is NON_COMPLIANT | mp.eq.4 can never be NOT_APPLICABLE | None |
| mp.info.6 | EV-06 | Counts 9p mounts (lima host shares) as another machine | A share of the hypervisor passes as a remote copy | None |
| mp.s.1 | EV-06 | Reads only Postfix, and the manager carries NON_COMPLIANT when P-01 names external machines | An organisation with hosted mail tops at 71 % | None |
| mp.s.4 | EV-02 | Requires `policy drop`; a firewalld default-deny setup (accept with a final reject) fails | False NON_COMPLIANT | None |
| mp.com.1, mp.com.4, mp.s.1, mp.s.2, mp.s.3 | EV-01 | `fuente` also matches `agent.name`, so any alert of the named agent counts as platform logs | Passes without the platform's logs | None |
| mp.com.3, mp.s.1, mp.s.2, mp.s.3, mp.s.4 | indicator evidences | Indicators only check that the rule is loaded with level 1 or more, not that its source exists | Squid or Postfix rules pass without a proxy or mail server | None |
| mp.sw.2 | EV-01, EV-07 | EV-01 only checks that the package column is not empty; EV-07 passes when the pre-production machine does not exist | Passes without proof | None |
| mp.sw.2 | — | `/usr/local/bin/oscompliance-agent` and the engine belong to no package | The product's own software is invisible to mp.sw.2 | None |

## power-ens-wazuh

| Gap | Effect | Workaround here |
|---|---|---|
| The first configuration save needs the dashboard UI; `set-parameters.py` refuses before it | No unattended initial configuration | None. The operator saves it in Power ENS |
| `set-parameters.py` and `inject-control.py` need a clone of the repository and disable TLS verification | They cannot run from a release, and not safely | Not used |
| `deploy-plugin.sh` polls `https://localhost:443` only, ignores the result, and leaves `package.json.before-*` files | On a distributed install the dashboard listens on the node address, so the poll never answers and the script reports success on `systemctl is-active` alone; leftovers accumulate | `osc_dashboard` and `osc_verify` read `server.host` and `server.port` from `opensearch_dashboards.yml` |
| Disabling a control in Configuración records no reason; only the configuration `changeReason` is kept | A scope decision, such as mp.s.1 on a system without e-mail, has no reason next to the control | Record the reason in the change reason and in the Declaración de Aplicabilidad |
| `PUT /api/powerEns/configuration` does not fill the catalog controls; the client must send the whole document | The first save cannot be scripted against the API without rebuilding the browser's document | None. The operator saves it in Power ENS, or a headless browser does |
| Each configuration save sends the whole document, catalog descriptions included, with paths, sudo rules and commands as plain text | Behind a WAF with OWASP CRS (mp.s.2), every save is blocked with 403 (CRS 930120 and 932100 to 932160, anomaly score 585 on 2026-12-09) | A WAF exclusion that removes the `attack-rce` and `attack-lfi` tags on `ARGS` for `PUT` and `POST` to `/api/powerEns/*` only |

## oscompliance-agent-doctor-ens

| Gap | Effect | Workaround here |
|---|---|---|
| No release assets | It cannot be installed from a release | `diagnostics.yml` runs it only when it is already installed |
| Text output only, Linux only, no engine, indexer, API or plugin checks | Agents cannot parse it | `verify.yml` covers those checks |

## skill-power-ens

| Gap | Effect | Workaround here |
|---|---|---|
| The deploy skill says a remote master install needs the operator's terminal | Not true when the secrets are in the environment: `engine-users.sh` reads them | These playbooks install the master unattended |
