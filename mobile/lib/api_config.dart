// Openapi Generator last run: : 2026-03-09T16:50:29.573453
import 'package:openapi_generator_annotations/openapi_generator_annotations.dart';


@Openapi(
  additionalProperties: DioProperties(
    pubName: 'my_api_client',       // Name of the generated package
  ),
  inputSpec: RemoteSpec(path: 'http://localhost:5000/swagger.json'), // Or LocalSpec(path: 'openapi.yaml')
  generatorName: Generator.dio,     // 'dio' is generally preferred over 'dart'
  outputDirectory: 'api/client',    // Where the code will land
)
class ApiConfig extends OpenapiGeneratorConfig {}