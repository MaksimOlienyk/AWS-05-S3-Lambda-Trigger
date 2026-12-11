import json
from urllib.parse import unquote_plus


def handler(event, context):
    for record in event.get("Records", []):
        item = record["s3"]
        print(json.dumps({
            "event": record["eventName"],
            "bucket": item["bucket"]["name"],
            "key": unquote_plus(item["object"]["key"]),
            "size": item["object"].get("size"),
        }))
