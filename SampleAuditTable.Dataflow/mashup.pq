[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
shared DBName = "gbs-trutesta-sandbox-prod" meta [IsParameterQuery = true, IsParameterQueryRequired = false, Type = type text, List = {"gbs-trutesta-sandbox", "gbs-trutesta-production", "gbs-trutesta-sandbox-prod"}, DefaultValue = "gbs-trutesta-sandbox"];
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "SampleAudit_DailySnapshot_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "id", DestinationColumnName = "id"], [SourceColumnName = "date", DestinationColumnName = "date"], [SourceColumnName = "Status", DestinationColumnName = "Status"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared SampleAudit_DailySnapshot = let
  Source = PostgreSQL.Database("localhost", DBName, [Query = "SELECT id,  now()- interval '5 hour' as Date,#(lf)CASE #(lf)WHEN status_code = 'sample.piece.status.received' THEN 'Received'#(lf)WHEN status_code='sample.piece.status.assembled' THEN 'Assembled'#(lf)WHEN status_code='sample.piece.status.request.disposal' THEN 'Request Disposal'#(lf)ELSE 'Transferred'#(lf)END AS ""Status""#(lf)FROM trutesta_sampletracker.sample_piece  #(lf)where status_code in ('sample.piece.status.received', 'sample.piece.status.assembled', 'sample.piece.status.request.disposal', 'sample.piece.status.transferred')#(lf)", CreateNavigationProperties = false]),
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"date", type date}})
in
  #"Changed column type";
shared SampleAudit_DailySnapshot_DataDestination = let
  Pattern = Fabric.Warehouse([HierarchicalNavigation = null, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "4a0f34fa-bad3-4e18-9a9e-c0d9d59b232d"]}[Data],
  Navigation_2 = Navigation_1{[warehouseId = "793ec13f-6e94-41f7-925f-2177982741b6"]}[Data],
  TableNavigation = Navigation_2{[Schema = "dbo", Item = "SampleAudit_DailySnapshot"]}[Data]
in
  TableNavigation;
