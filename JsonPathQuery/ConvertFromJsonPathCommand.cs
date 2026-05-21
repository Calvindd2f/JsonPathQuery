using System;
using System.Collections;
using System.Collections.Generic;
using System.Management.Automation;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;

namespace JsonPathQuery
{
    [Cmdlet(VerbsData.ConvertFrom, "JsonPath")]
    [OutputType(typeof(PSObject), typeof(object))]
    public class ConvertFromJsonPathCommand : PSCmdlet
    {
        [Parameter(Mandatory = true, Position = 0)]
        public string Expression { get; set; }

        [Parameter(Mandatory = true, ValueFromPipeline = true)]
        public object InputObject { get; set; }

        [Parameter]
        public SwitchParameter AsJson { get; set; }

        [Parameter]
        public SwitchParameter Path { get; set; }

        [Parameter]
        public SwitchParameter Indent { get; set; }

        [Parameter]
        public SwitchParameter Accumulate { get; set; }

        private List<object> _accumulatedInputs;

        protected override void BeginProcessing()
        {
            if (Accumulate.IsPresent)
            {
                _accumulatedInputs = new List<object>();
            }
        }

        protected override void ProcessRecord()
        {
            if (InputObject == null) return;

            if (Accumulate.IsPresent)
            {
                _accumulatedInputs.Add(InputObject);
            }
            else
            {
                ProcessInput(InputObject);
            }
        }

        protected override void EndProcessing()
        {
            if (Accumulate.IsPresent && _accumulatedInputs != null && _accumulatedInputs.Count > 0)
            {
                // Check if all accumulated inputs are strings
                bool allStrings = true;
                foreach (var input in _accumulatedInputs)
                {
                    object target = input;
                    if (input is PSObject psObj)
                    {
                        target = psObj.BaseObject;
                    }

                    if (target != null && !(target is string))
                    {
                        allStrings = false;
                        break;
                    }
                }

                if (allStrings)
                {
                    // Combine all strings into a single text block (e.g. multiline JSON document)
                    var sb = new System.Text.StringBuilder();
                    foreach (var input in _accumulatedInputs)
                    {
                        object target = input;
                        if (input is PSObject psObj)
                        {
                            target = psObj.BaseObject;
                        }
                        if (target is string s)
                        {
                            sb.AppendLine(s);
                        }
                    }
                    ProcessInput(sb.ToString());
                }
                else
                {
                    // Treat the accumulated inputs as a list/array of objects.
                    // Convert the whole collection into a single JArray and query it.
                    ProcessInput(_accumulatedInputs);
                }
            }
        }

        private void ProcessInput(object input)
        {
            JToken rootToken = null;
            object target = input;

            if (input is PSObject psObj)
            {
                target = psObj.BaseObject;
            }

            if (target == null) return;

            if (target is string jsonString)
            {
                string trimmed = jsonString.Trim();
                if (string.IsNullOrEmpty(trimmed)) return;

                try
                {
                    rootToken = JToken.Parse(trimmed);
                }
                catch (JsonReaderException ex)
                {
                    WriteError(new ErrorRecord(
                        ex,
                        "InvalidJson",
                        ErrorCategory.InvalidData,
                        jsonString));
                    return;
                }
            }
            else
            {
                try
                {
                    rootToken = ConvertObjectToJToken(input);
                }
                catch (Exception ex)
                {
                    WriteError(new ErrorRecord(
                        ex,
                        "ConversionError",
                        ErrorCategory.InvalidData,
                        input));
                    return;
                }
            }

            if (rootToken == null) return;

            IEnumerable<JToken> matches;
            try
            {
                matches = rootToken.SelectTokens(Expression);
            }
            catch (JsonException ex)
            {
                ThrowTerminatingError(new ErrorRecord(
                    ex,
                    "InvalidJsonPath",
                    ErrorCategory.InvalidArgument,
                    Expression));
                return;
            }

            if (matches == null) return;

            foreach (JToken match in matches)
            {
                if (Path.IsPresent)
                {
                    WriteObject(match.Path);
                }
                else if (AsJson.IsPresent)
                {
                    var formatting = Indent.IsPresent ? Formatting.Indented : Formatting.None;
                    WriteObject(match.ToString(formatting));
                }
                else
                {
                    WriteObject(ConvertJTokenToPSObject(match));
                }
            }
        }

        private JToken ConvertObjectToJToken(object obj)
        {
            return ConvertObjectToJTokenInternal(obj, new HashSet<object>());
        }

        private JToken ConvertObjectToJTokenInternal(object obj, HashSet<object> visited)
        {
            if (obj == null)
            {
                return JValue.CreateNull();
            }

            if (obj is PSObject psObj)
            {
                obj = psObj.BaseObject;
                if (obj == null)
                {
                    return JValue.CreateNull();
                }

                if (obj is PSCustomObject)
                {
                    if (!visited.Add(psObj))
                    {
                        return JValue.CreateNull();
                    }

                    try
                    {
                        var jObj = new JObject();
                        foreach (var prop in psObj.Properties)
                        {
                            try
                            {
                                if (prop.IsGettable)
                                {
                                    jObj[prop.Name] = ConvertObjectToJTokenInternal(prop.Value, visited);
                                }
                            }
                            catch
                            {
                                // Ignore unreadable properties
                            }
                        }
                        return jObj;
                    }
                    finally
                    {
                        visited.Remove(psObj);
                    }
                }
            }

            if (obj is string s) return new JValue(s);
            if (obj is bool b) return new JValue(b);
            if (obj is char c) return new JValue(c);

            bool isValueType = obj.GetType().IsValueType;
            if (!isValueType)
            {
                if (!visited.Add(obj))
                {
                    return JValue.CreateNull();
                }
            }

            try
            {
                if (obj is int || obj is long || obj is short || obj is byte || obj is sbyte ||
                    obj is uint || obj is ulong || obj is ushort)
                {
                    return JValue.FromObject(obj);
                }
                if (obj is float || obj is double || obj is decimal)
                {
                    return JValue.FromObject(obj);
                }
                if (obj is DateTime dt) return new JValue(dt);
                if (obj is DateTimeOffset dto) return new JValue(dto);
                if (obj is Guid guid) return new JValue(guid);
                if (obj is Uri uri) return new JValue(uri);

                if (obj is IDictionary dict)
                {
                    var jObj = new JObject();
                    foreach (DictionaryEntry entry in dict)
                    {
                        string key = entry.Key?.ToString() ?? string.Empty;
                        jObj[key] = ConvertObjectToJTokenInternal(entry.Value, visited);
                    }
                    return jObj;
                }

                if (obj is IEnumerable enumerable)
                {
                    var jArr = new JArray();
                    foreach (var item in enumerable)
                    {
                        jArr.Add(ConvertObjectToJTokenInternal(item, visited));
                    }
                    return jArr;
                }

                var defaultPSObj = PSObject.AsPSObject(obj);
                var defaultJObj = new JObject();
                foreach (var prop in defaultPSObj.Properties)
                {
                    try
                    {
                        if (prop.IsGettable)
                        {
                            defaultJObj[prop.Name] = ConvertObjectToJTokenInternal(prop.Value, visited);
                        }
                    }
                    catch
                    {
                        // Ignore unreadable properties
                    }
                }
                return defaultJObj;
            }
            finally
            {
                if (!isValueType)
                {
                    visited.Remove(obj);
                }
            }
        }

        private object ConvertJTokenToPSObject(JToken token)
        {
            switch (token)
            {
                case JObject jObject:
                    var psObject = new PSObject();
                    foreach (JProperty property in jObject.Properties())
                    {
                        psObject.Properties.Add(
                            new PSNoteProperty(property.Name, ConvertJTokenToPSObject(property.Value)));
                    }
                    return psObject;

                case JArray jArray:
                    var list = new List<object>();
                    foreach (JToken item in jArray)
                    {
                        list.Add(ConvertJTokenToPSObject(item));
                    }
                    return list.ToArray();

                case JValue jValue:
                    return jValue.Value;

                default:
                    return null;
            }
        }
    }
}