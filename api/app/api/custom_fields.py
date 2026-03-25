from flask_restx import fields


class NonEmptyString(fields.String):
    def format(self, value):
        formatted = super().format(value)
        if not formatted.strip():
            raise fields.MarshallingError("Value must be a non-empty string")
        return formatted

    def schema(self):
        schema = super().schema()
        schema["minLength"] = 1
        schema["pattern"] = r".*\S.*"
        return schema
