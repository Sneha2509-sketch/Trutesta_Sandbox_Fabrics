section Section1;
shared tenant_user = let
    Source = PostgreSQL.Database("localhost", DBName, [CreateNavigationProperties = false]),
    Navigation = Source{[Schema = "trutesta_tenant", Item = "tenant_user"]}[Data]
in
    Navigation;
shared Version = "1.0.3" meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type text];
shared DBName = "gbs-trutesta-sandbox-prod" meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type text, List = {"gbs-trutesta-sandbox", "gbs-trutesta-production", "gbs-trutesta-qa", "gbs-trutesta-sandbox-prod"}, DefaultValue = "gbs-trutesta-production"];
shared Tenant_DF_Version = let
    Source = Version,
    #"Converted to Table" = #table(1, {{Source}}),
    #"Renamed Columns" = Table.RenameColumns(#"Converted to Table", {{"Column1", "Version"}}),
    #"Transform columns" = Table.TransformColumnTypes(#"Renamed Columns", {{"Version", type text}}),
    #"Replace errors" = Table.ReplaceErrorValues(#"Transform columns", {{"Version", null}})
in
    #"Replace errors";
shared Tenant_DF_DBName = let
    Source = DBName,
    #"Converted to Table" = #table(1, {{Source}}),
    #"Renamed Columns" = Table.RenameColumns(#"Converted to Table", {{"Column1", "DBName"}}),
    #"Transform columns" = Table.TransformColumnTypes(#"Renamed Columns", {{"DBName", type text}}),
    #"Replace errors" = Table.ReplaceErrorValues(#"Transform columns", {{"DBName", null}})
in
    #"Replace errors";
shared TenantDFLastUpdated = let
    Source = DateTimeZone.UtcNow(),
    #"Convert to table" = Table.FromValue(Source),
    #"Renamed columns" = Table.RenameColumns(#"Convert to table", {{"Value", "Updated Time in UTC"}})
in
    #"Renamed columns";
shared tenant_user_log = let
    Source = PostgreSQL.Database("localhost", DBName),
    #"Navigation 1" = Source{[Schema = "trutesta_tenant", Item = "tenant_user_log"]}[Data],
    #"Remove columns" = Table.RemoveColumns(#"Navigation 1", Table.ColumnsOfType(#"Navigation 1", {type table, type record, type list, type nullable binary, type binary, type function})),
    #"Filtered rows" = Table.SelectRows(#"Remove columns", each ([event_name] = "tenant.user.logged.success")),
    #"Removed other columns" = Table.SelectColumns(#"Filtered rows", {"id", "tenant_user_id", "date_created", "application_name"}),
    #"Removed other columns 1" = Table.SelectColumns(#"Removed other columns", {"tenant_user_id", "date_created", "application_name"})
in
    #"Removed other columns 1";
