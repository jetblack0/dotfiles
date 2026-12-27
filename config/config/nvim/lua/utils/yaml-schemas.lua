-- Schemas for yaml files. Some are used by filename, the rest are added as a
-- comment on demand:
--   <leader>T   detect the schema from the content
--   <leader>t   pick one from a list
local M = {}

-- Used in the links of the kubernetes schemas.
M.kubernetes_version = "v1.35.1"

-- url      the schema
-- files    optional: filenames that get it without a comment. Keep them exact:
--          a leading or trailing * matches folder names too
-- content  optional: <leader>T picks it when a document has all of these
--          (lua patterns, matched against the start of a line)
M.schemas = {
  {
    name = "Docker compose",
    url = "https://raw.githubusercontent.com/compose-spec/compose-go/master/schema/compose-spec.json",
    files = { "{compose,docker-compose}.{yml,yaml}", "{compose,docker-compose}.*.{yml,yaml}" },
    content = { "services:%s*$", "%s+image:%s*%S+[:/]%S" }, -- image: name:tag
  },
  -- CI
  {
    name = "GitHub workflow",
    url = "https://www.schemastore.org/github-workflow.json",
    files = { ".github/workflows/*.{yml,yaml}" },
  },
  {
    name = "GitLab CI",
    url = "https://gitlab.com/gitlab-org/gitlab-foss/-/raw/master/app/assets/javascripts/editor/schema/ci.json",
    files = { "**/.gitlab-ci.{yml,yaml}", "**/*.gitlab-ci.{yml,yaml}" },
  },
  {
    name = "Bitbucket pipelines",
    url = "https://api.bitbucket.org/schemas/pipelines-configuration",
    files = { "bitbucket-pipelines.{yml,yaml}" },
  },
  -- Kubernetes: plain resources are not listed, <leader>T builds their link
  {
    name = "Helm Chart.yaml",
    url = "https://www.schemastore.org/chart.json",
    files = { "Chart.yaml" },
  },
  {
    name = "Kustomization",
    url = "https://www.schemastore.org/kustomization.json",
    files = { "kustomization.{yml,yaml}" },
    content = { "apiVersion:%s*kustomize%.config%.k8s%.io/", "kind:%s*Kustomization" },
  },
  {
    name = "eksctl",
    url = "https://raw.githubusercontent.com/weaveworks/eksctl/main/pkg/apis/eksctl.io/v1alpha5/assets/schema.json",
    content = { "apiVersion:%s*eksctl%.io/" },
  },
  {
    name = "AWS CloudFormation",
    url = "https://raw.githubusercontent.com/awslabs/goformation/master/schema/cloudformation.schema.json",
    content = { "Resources:%s*$", "%s+Type:%s*[\"']?AWS::" },
  },
  -- Observability
  {
    name = "Promtail",
    url = "https://www.schemastore.org/promtail.json",
    content = { "clients:%s*$", "scrape_configs:" },
  },
  {
    name = "Prometheus config",
    url = "https://www.schemastore.org/prometheus.json",
    files = { "prometheus.yml" },
    content = { "scrape_configs:" },
  },
  {
    name = "Prometheus rules",
    url = "https://www.schemastore.org/prometheus.rules.json",
    content = { "groups:%s*$", "%s+-?%s*rules:%s*$" },
  },
  {
    name = "Alertmanager",
    url = "https://www.schemastore.org/prometheus-alertmanager.json",
    files = { "alertmanager.yml" },
    content = { "route:%s*$", "receivers:%s*$" },
  },
  {
    name = "Loki",
    url = "https://www.schemastore.org/loki.json",
    content = { "schema_config:%s*$" },
  },
  {
    name = "OpenTelemetry Collector",
    url = "https://raw.githubusercontent.com/dash0hq/otelbin/main/packages/otelbin/src/components/monaco-editor/schema.json",
    content = { "receivers:%s*$", "service:%s*$", "%s+pipelines:%s*$" },
  },
  -- Others
  {
    name = "OpenAPI",
    url = "https://www.schemastore.org/openapi-3.X.json",
    files = { "openapi.{yml,yaml}" },
    content = { "openapi:%s*[\"']?3%." },
  },
  {
    name = "pnpm workspace",
    url = "https://www.schemastore.org/pnpm-workspace.json",
    files = { "pnpm-workspace.yaml" },
  },
  {
    name = "pre-commit",
    url = "https://www.schemastore.org/pre-commit-config.json",
    files = { ".pre-commit-config.yaml" },
  },
  {
    name = "lazygit",
    url = "https://raw.githubusercontent.com/jesseduffield/lazygit/master/schema/config.json",
    files = { "**/lazygit/config.yml" },
  },
  {
    name = "No schema (turn checks off)",
    url = "none",
  },
}

local SCHEMASTORE = "https://www.schemastore.org/api/json/catalog.json"
local MODELINE = "# yaml-language-server: $schema="


-- Detection
-- ---------------------------------------------
--- The yaml documents of a buffer: `first` is the row where a comment goes,
--- `comment` the row of an existing one (both 0-based).
local function documents(buf)
  local docs = { { first = 0, lines = {} } }
  for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
    local doc = docs[#docs]
    if line:match("^%-%-%-%s*$") or line:match("^%-%-%-%s+#") then
      -- A comment above the `---` still belongs to the document below it.
      docs[#docs + 1] = { first = i, lines = {}, comment = not doc.body and doc.comment or nil }
    elseif line:match("^%s*$") or line:match("^#") then
      if not doc.body and line:match("^#%s*yaml%-language%-server:%s*%$schema=") then
        doc.comment = i - 1
      elseif i == 1 and line:match("^#cloud%-config") then
        doc.first = 1 -- has to stay the first line
      end
    else
      doc.body = true
      doc.lines[#doc.lines + 1] = line
    end
  end
  return vim.tbl_filter(function(doc) return doc.body end, docs)
end

local function has_all(doc, patterns)
  return vim.iter(patterns):all(function(pattern)
    return vim.iter(doc.lines):any(function(line) return line:match("^" .. pattern) ~= nil end)
  end)
end

local function top_level(doc, key)
  for _, line in ipairs(doc.lines) do
    local value = line:match("^" .. key .. ":%s*[\"']?([%w%.%-/]+)[\"']?%s*$")
      or line:match("^" .. key .. ":%s*[\"']?([%w%.%-/]+)[\"']?%s+#")
    if value then return value:lower() end
  end
end

--- Kubernetes has a schema per kind, so the link is built from the document.
--- Returns the links to try, in order.
local function kubernetes_urls(doc)
  local api, kind = top_level(doc, "apiVersion"), top_level(doc, "kind")
  if not (api and kind) then return {} end
  local group, version = api:match("^(.+)/(.+)$")
  local builtin = ("https://raw.githubusercontent.com/yannh/kubernetes-json-schema/master/%s-standalone-strict/%s.json")
    :format(M.kubernetes_version, table.concat(
      group and { kind, group:match("^[^.]+"), version } or { kind, api }, "-"))
  if not group then return { builtin } end

  local custom = ("https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/%s/%s_%s.json")
    :format(group, kind, version)
  if not group:find(".", 1, true) then return { builtin } end
  return vim.endswith(group, ".k8s.io") and { builtin, custom } or { custom }
end

local function detect(doc)
  for _, schema in ipairs(M.schemas) do
    if schema.content and has_all(doc, schema.content) then return { schema.url } end
  end
  return kubernetes_urls(doc)
end

local known = {} -- link -> whether it exists

--- Calls `done` once every link has been looked up. Not every kind has a schema.
local function look_up(urls, done)
  urls = vim.tbl_filter(function(url) return known[url] == nil end, urls)
  local left, offline = #urls, false
  if left == 0 then return done(offline) end
  for _, url in ipairs(urls) do
    vim.system({ "curl", "-sIL", "-m", "10", "-o", "/dev/null", "-w", "%{http_code}", url }, { text = true },
      vim.schedule_wrap(function(result)
        if result.stdout == "200" or result.stdout == "404" then
          known[url] = result.stdout == "200"
        else
          offline = true
        end
        left = left - 1
        if left == 0 then done(offline) end
      end))
  end
end


-- The comment
-- ---------------------------------------------
local function set_comment(buf, doc, url)
  local row = doc.comment or doc.first
  local lines = { MODELINE .. url }
  if not doc.comment and row == 0 then lines[2] = "" end
  vim.api.nvim_buf_set_lines(buf, row, doc.comment and row + 1 or row, false, lines)
end

--- Detect the schema of every document and add or update its comment.
function M.detect()
  local buf = vim.api.nvim_get_current_buf()
  local urls = {}
  for _, doc in ipairs(documents(buf)) do vim.list_extend(urls, detect(doc)) end
  if #urls == 0 then
    vim.notify("Schema not recognised, pick one", vim.log.levels.WARN)
    return M.pick()
  end

  look_up(vim.list.unique(urls), function(offline)
    if not vim.api.nvim_buf_is_valid(buf) then return end
    if offline then
      return vim.notify("Could not reach the schema server", vim.log.levels.ERROR)
    end
    -- Read the buffer again, it may have changed. Last document first, so the
    -- rows of the others stay right.
    local docs, missing = documents(buf), {}
    for i = #docs, 1, -1 do
      local url = vim.iter(detect(docs[i])):find(function(u) return known[u] end)
      if url then
        set_comment(buf, docs[i], url)
      else
        table.insert(missing, 1, top_level(docs[i], "kind") or ("document " .. i))
      end
    end
    if #missing > 0 then
      vim.notify("No schema found for: " .. table.concat(missing, ", "), vim.log.levels.WARN)
    else
      vim.notify(("Schema added to %d document%s"):format(#docs, #docs == 1 and "" or "s"))
    end
  end)
end

local function select(schemas, done)
  vim.ui.select(schemas, {
    prompt = "Select yaml schema",
    format_item = function(schema) return schema.name end,
  }, function(schema)
    if schema then done(schema) end
  end)
end

--- The hundreds of schemas on schemastore.org, downloaded once per session.
local store
local function select_from_store(done)
  if store then return select(store, done) end
  vim.notify("Loading the list from SchemaStore...")
  vim.system({ "curl", "-sfL", "-m", "30", SCHEMASTORE }, { text = true }, vim.schedule_wrap(function(result)
    local ok, catalog = pcall(vim.json.decode, result.stdout)
    if result.code ~= 0 or not ok then
      return vim.notify("Could not load the list from SchemaStore", vim.log.levels.ERROR)
    end
    store = catalog.schemas
    select(store, done)
  end))
end

--- Pick a schema for the document under the cursor.
function M.pick()
  local buf, row = vim.api.nvim_get_current_buf(), vim.api.nvim_win_get_cursor(0)[1] - 1
  local function add(schema)
    local docs = documents(buf)
    local target = docs[1] or { first = 0 }
    for _, doc in ipairs(docs) do
      if doc.first <= row then target = doc end
    end
    set_comment(buf, target, schema.url)
  end

  local more = { name = "More from SchemaStore..." }
  select(vim.list_extend({ more }, M.schemas), function(schema)
    if schema == more then return select_from_store(add) end
    add(schema)
  end)
end


--- The schemas yamlls picks by filename, for its `yaml.schemas` setting.
function M.by_filename()
  local schemas = {}
  for _, schema in ipairs(M.schemas) do
    if schema.files then schemas[schema.url] = schema.files end
  end
  return schemas
end

return M
