import os
import json
import boto3
from datetime import datetime

def lambda_handler(event, context):
    """
    Process monitoring data from DynamoDB
    - Reads data from DynamoDB table
    - Processes metrics
    - Returns processed results
    """
    dynamodb = boto3.resource('dynamodb')
    table_name = os.environ.get('DYNAMODB_TABLE', 'monitoring-data')
    table = dynamodb.Table(table_name)

    try:
        # Get metrics from DynamoDB
        response = table.scan()
        items = response.get('Items', [])

        # Process metrics (example: calculate averages)
        processed_data = {
            'timestamp': datetime.now().isoformat(),
            'metrics_count': len(items),
            'processed': True
        }

        return {
            'statusCode': 200,
            'body': json.dumps(processed_data)
        }

    except Exception as e:
        return {
            'statusCode': 500,
            'body': json.dumps({'error': str(e)})
        }