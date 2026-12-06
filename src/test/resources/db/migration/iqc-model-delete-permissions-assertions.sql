SELECT IF(
    EXISTS (
        SELECT 1
        FROM base_org_resource target_resource
        WHERE target_resource.application = 'iac-platform'
          AND target_resource.code = 'iac:model:delete'
          AND target_resource.status = 'ACTIVE'
          AND target_resource.url = '/api/iac/agent-assets/models/{id}'
          AND target_resource.method = 'DELETE'
    )
    AND EXISTS (
        SELECT 1
        FROM base_org_resource source_resource
        WHERE source_resource.application = 'iqc-platform'
          AND source_resource.code = 'iqc:model:manage'
    )
    AND EXISTS (
        SELECT 1
        FROM base_org_resource source_resource
        JOIN base_org_role_resource source_grant ON source_grant.resource_id = source_resource.id
        WHERE source_resource.application = 'iqc-platform'
          AND source_resource.code = 'iqc:model:manage'
    )
    AND NOT EXISTS (
        SELECT 1
        FROM base_org_resource target_resource
        JOIN base_org_role_resource target_grant ON target_grant.resource_id = target_resource.id
        WHERE target_resource.application = 'iac-platform'
          AND target_resource.code = 'iac:model:delete'
          AND NOT EXISTS (
              SELECT 1
              FROM base_org_resource source_resource
              JOIN base_org_role_resource source_grant ON source_grant.resource_id = source_resource.id
              WHERE source_resource.application = 'iqc-platform'
                AND source_resource.code = 'iqc:model:manage'
                AND source_grant.role_id = target_grant.role_id
          )
    )
    AND NOT EXISTS (
        SELECT 1
        FROM base_org_resource source_resource
        JOIN base_org_role_resource source_grant ON source_grant.resource_id = source_resource.id
        WHERE source_resource.application = 'iqc-platform'
          AND source_resource.code = 'iqc:model:manage'
          AND NOT EXISTS (
              SELECT 1
              FROM base_org_resource target_resource
              JOIN base_org_role_resource target_grant ON target_grant.resource_id = target_resource.id
              WHERE target_resource.application = 'iac-platform'
                AND target_resource.code = 'iac:model:delete'
                AND target_resource.status = 'ACTIVE'
                AND target_resource.url = '/api/iac/agent-assets/models/{id}'
                AND target_resource.method = 'DELETE'
                AND target_grant.role_id = source_grant.role_id
          )
    ),
    'PASS', 'FAIL'
);
