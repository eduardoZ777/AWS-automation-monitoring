import os
import json
import boto3

def lambda_handler(event, context):
    # Exemplo: recebe dados do evento e salva em uma tabela DynamoDB
    dynamodb = boto3.resource('dynamodb')
    table_name = os.environ.get('DYNAMODB_TABLE', 'monitoring-data')
    table = dynamodb.Table(table_name)

    # Supondo que o evento contenha um campo 'data'
    data = event.get('data', {})
    response = table.put_item(Item=data)

    return {
        'statusCode': 200,
        'body': json.dumps({'message': 'Data ingested', 'response': response})
    }