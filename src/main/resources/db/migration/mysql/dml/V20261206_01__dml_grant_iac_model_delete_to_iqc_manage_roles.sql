SET NAMES utf8mb4;

-- Reuse exactly the roles that already hold IQC model-management permission.
-- The IAC API resource is activated here so the authorization grant is present
-- even when base-organization migrations run before IAC governance registration.
INSERT INTO base_org_resource
    (id, name, code, type, url, method, description, application, product_code, source, status,
     created_time, updated_time, created_by, updated_by)
SELECT CONCAT('IACMD', LEFT(SHA2('iac:model:delete', 256), 15)),
       '删除未被引用的模型配置', 'iac:model:delete', 'iac',
       '/api/iac/agent-assets/models/{id}', 'DELETE',
       '删除未被 Agent 当前配置、历史版本及冻结快照引用的模型配置',
       'iac-platform', 'COMMON', 'ANNOTATION', 'ACTIVE', now(3), now(3), 'system', 'system'
ON DUPLICATE KEY UPDATE
    name = VALUES(name), type = VALUES(type), url = VALUES(url), method = VALUES(method),
    description = VALUES(description), application = VALUES(application),
    product_code = VALUES(product_code), source = VALUES(source), status = VALUES(status),
    updated_time = VALUES(updated_time), updated_by = VALUES(updated_by);

INSERT INTO base_org_role_resource
    (id, role_id, resource_id, created_time, updated_time, created_by, updated_by)
SELECT DISTINCT CONCAT('IACMG', LEFT(SHA2(CONCAT(CHAR_LENGTH(source_grant.role_id), ':', source_grant.role_id, ':',
                                    CHAR_LENGTH(target_resource.id), ':', target_resource.id), 256), 15)),
       source_grant.role_id, target_resource.id,
       now(3), now(3), 'system', 'system'
FROM base_org_role_resource source_grant
JOIN base_org_resource source_resource ON source_resource.id = source_grant.resource_id
JOIN base_org_resource target_resource
  ON target_resource.application = 'iac-platform'
 AND target_resource.code = 'iac:model:delete'
 AND target_resource.status = 'ACTIVE'
LEFT JOIN base_org_role_resource existing
  ON existing.role_id = source_grant.role_id
 AND existing.resource_id = target_resource.id
WHERE source_resource.application = 'iqc-platform'
  AND source_resource.code = 'iqc:model:manage'
  AND existing.id IS NULL;
