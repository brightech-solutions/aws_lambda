"""
Unit tests for Lambda function
"""
import json
import os
import pytest
from unittest.mock import Mock, patch, MagicMock
import sys
from pathlib import Path

# Add parent directory to path to import the lambda module
sys.path.insert(0, str(Path(__file__).parent.parent))

from index import (
    lambda_handler, 
    LambdaProcessor, 
    create_response
)


class TestLambdaProcessor:
    """Test cases for LambdaProcessor class"""
    
    def test_init_default_environment(self):
        """Test processor initialization with default environment"""
        processor = LambdaProcessor()
        assert processor.environment == 'development'
        assert processor.log_level == 'INFO'
    
    def test_init_custom_environment(self):
        """Test processor initialization with custom environment"""
        processor = LambdaProcessor(environment='production')
        assert processor.environment == 'production'
    
    @patch.dict(os.environ, {'ENVIRONMENT': 'staging', 'LOG_LEVEL': 'DEBUG'})
    def test_init_from_env_vars(self):
        """Test processor initialization from environment variables"""
        processor = LambdaProcessor()
        assert processor.environment == 'staging'
        assert processor.log_level == 'DEBUG'
    
    def test_validate_event_valid_dict(self):
        """Test event validation with valid dictionary"""
        processor = LambdaProcessor()
        event = {'key': 'value'}
        assert processor.validate_event(event) is True
    
    def test_validate_event_invalid_type(self):
        """Test event validation with invalid type"""
        processor = LambdaProcessor()
        with pytest.raises(ValueError, match="Event must be a dictionary"):
            processor.validate_event("not a dict")
    
    def test_validate_event_invalid_http_method(self):
        """Test event validation with invalid HTTP method"""
        processor = LambdaProcessor()
        event = {'httpMethod': 'INVALID'}
        with pytest.raises(ValueError, match="Invalid HTTP method"):
            processor.validate_event(event)
    
    def test_validate_event_valid_http_methods(self):
        """Test event validation with all valid HTTP methods"""
        processor = LambdaProcessor()
        valid_methods = ['GET', 'POST', 'PUT', 'DELETE', 'PATCH']
        
        for method in valid_methods:
            event = {'httpMethod': method}
            assert processor.validate_event(event) is True
    
    def test_process_api_gateway_event(self):
        """Test processing API Gateway event"""
        processor = LambdaProcessor(environment='test')
        event = {
            'httpMethod': 'POST',
            'path': '/api/users',
            'body': '{"name": "John Doe", "email": "john@example.com"}'
        }
        
        result = processor.process_event(event)
        
        assert result['message'] == 'Processed POST request to /api/users'
        assert result['method'] == 'POST'
        assert result['path'] == '/api/users'
        assert result['body'] == {'name': 'John Doe', 'email': 'john@example.com'}
        assert result['environment'] == 'test'
    
    def test_process_api_gateway_event_invalid_json_body(self):
        """Test processing API Gateway event with invalid JSON body"""
        processor = LambdaProcessor()
        event = {
            'httpMethod': 'POST',
            'path': '/api/data',
            'body': 'not-json-data'
        }
        
        result = processor.process_event(event)
        
        assert result['body'] == 'not-json-data'  # Should return raw body if not JSON
    
    def test_process_sqs_event(self):
        """Test processing SQS event"""
        processor = LambdaProcessor(environment='test')
        event = {
            'Records': [
                {'body': 'Message 1'},
                {'body': 'Message 2'},
                {'body': 'Message 3'}
            ]
        }
        
        result = processor.process_event(event)
        
        assert result['message'] == 'Processed 3 SQS messages'
        assert result['recordCount'] == 3
        assert result['environment'] == 'test'
    
    def test_process_sqs_event_empty_records(self):
        """Test processing SQS event with no records"""
        processor = LambdaProcessor()
        event = {'Records': []}
        
        result = processor.process_event(event)
        
        assert result['message'] == 'Processed 0 SQS messages'
        assert result['recordCount'] == 0
    
    def test_process_direct_invocation(self):
        """Test processing direct Lambda invocation"""
        processor = LambdaProcessor(environment='test')
        event = {
            'customKey': 'customValue',
            'data': [1, 2, 3]
        }
        
        result = processor.process_event(event)
        
        assert result['message'] == 'Lambda function executed successfully'
        assert result['environment'] == 'test'
        assert result['eventData'] == event


class TestCreateResponse:
    """Test cases for create_response function"""
    
    def test_create_basic_response(self):
        """Test creating basic response"""
        body = {'message': 'success'}
        response = create_response(200, body)
        
        assert response['statusCode'] == 200
        assert response['headers']['Content-Type'] == 'application/json'
        assert json.loads(response['body']) == body
    
    def test_create_response_with_request_id(self):
        """Test creating response with request ID"""
        body = {'message': 'success'}
        response = create_response(200, body, request_id='req-123')
        
        assert response['headers']['X-Request-ID'] == 'req-123'
    
    def test_create_response_with_custom_headers(self):
        """Test creating response with custom headers"""
        body = {'message': 'success'}
        custom_headers = {'X-Custom-Header': 'custom-value'}
        response = create_response(200, body, headers=custom_headers)
        
        assert response['headers']['X-Custom-Header'] == 'custom-value'
        assert response['headers']['Content-Type'] == 'application/json'
    
    def test_create_error_response(self):
        """Test creating error response"""
        body = {'error': 'Bad Request', 'message': 'Invalid input'}
        response = create_response(400, body)
        
        assert response['statusCode'] == 400
        assert json.loads(response['body']) == body


class TestLambdaHandler:
    """Test cases for lambda_handler function"""
    
    @pytest.fixture
    def mock_context(self):
        """Create mock Lambda context"""
        context = Mock()
        context.request_id = 'test-request-123'
        context.function_name = 'test-function'
        return context
    
    def test_lambda_handler_success_direct_invocation(self, mock_context):
        """Test successful direct Lambda invocation"""
        event = {'test': 'data', 'value': 42}
        
        response = lambda_handler(event, mock_context)
        
        assert response['statusCode'] == 200
        body = json.loads(response['body'])
        assert body['message'] == 'Lambda function executed successfully'
        assert body['requestId'] == 'test-request-123'
        assert body['functionName'] == 'test-function'
        assert body['eventData'] == event
    
    def test_lambda_handler_success_api_gateway(self, mock_context):
        """Test successful API Gateway event processing"""
        event = {
            'httpMethod': 'GET',
            'path': '/api/health'
        }
        
        response = lambda_handler(event, mock_context)
        
        assert response['statusCode'] == 200
        body = json.loads(response['body'])
        assert 'Processed GET request' in body['message']
        assert body['method'] == 'GET'
        assert body['path'] == '/api/health'
    
    def test_lambda_handler_validation_error(self, mock_context):
        """Test Lambda handler with validation error"""
        event = {'httpMethod': 'INVALID_METHOD'}
        
        response = lambda_handler(event, mock_context)
        
        assert response['statusCode'] == 400
        body = json.loads(response['body'])
        assert body['error'] == 'Bad Request'
        assert 'Invalid HTTP method' in body['message']
    
    def test_lambda_handler_exception_handling(self, mock_context):
        """Test Lambda handler exception handling"""
        # Force an exception by passing invalid event type
        event = "not a dictionary"
        
        response = lambda_handler(event, mock_context)
        
        assert response['statusCode'] == 400
        body = json.loads(response['body'])
        assert body['error'] == 'Bad Request'
        assert 'Event must be a dictionary' in body['message']
    
    @patch('index.LambdaProcessor.process_event')
    def test_lambda_handler_unexpected_exception(self, mock_process, mock_context):
        """Test Lambda handler with unexpected exception"""
        mock_process.side_effect = Exception("Unexpected error occurred")
        event = {'test': 'data'}
        
        response = lambda_handler(event, mock_context)
        
        assert response['statusCode'] == 500
        body = json.loads(response['body'])
        assert body['error'] == 'Internal server error'
        assert 'Unexpected error occurred' in body['message']
    
    def test_lambda_handler_without_context_attributes(self):
        """Test Lambda handler when context lacks attributes"""
        event = {'test': 'data'}
        context = Mock(spec=[])  # Empty context without attributes
        
        response = lambda_handler(event, context)
        
        assert response['statusCode'] == 200
        body = json.loads(response['body'])
        assert body['requestId'] == 'unknown'
        assert body['functionName'] == 'unknown'
    
    def test_lambda_handler_sqs_event(self, mock_context):
        """Test Lambda handler with SQS event"""
        event = {
            'Records': [
                {'body': json.dumps({'id': 1, 'action': 'create'})},
                {'body': json.dumps({'id': 2, 'action': 'update'})}
            ]
        }
        
        response = lambda_handler(event, mock_context)
        
        assert response['statusCode'] == 200
        body = json.loads(response['body'])
        assert body['message'] == 'Processed 2 SQS messages'
        assert body['recordCount'] == 2
    
    @patch.dict(os.environ, {'ENVIRONMENT': 'production', 'LOG_LEVEL': 'ERROR'})
    def test_lambda_handler_with_environment_variables(self, mock_context):
        """Test Lambda handler respects environment variables"""
        event = {'test': 'data'}
        
        response = lambda_handler(event, mock_context)
        
        assert response['statusCode'] == 200
        body = json.loads(response['body'])
        assert body['environment'] == 'production'


class TestIntegration:
    """Integration tests for the Lambda function"""
    
    def test_end_to_end_api_gateway_flow(self):
        """Test complete API Gateway request flow"""
        # Simulate API Gateway event
        event = {
            'httpMethod': 'POST',
            'path': '/api/users',
            'headers': {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer token123'
            },
            'body': json.dumps({
                'name': 'Alice Smith',
                'email': 'alice@example.com',
                'age': 30
            }),
            'queryStringParameters': {
                'include': 'metadata'
            }
        }
        
        # Create mock context
        context = Mock()
        context.request_id = 'api-req-456'
        context.function_name = 'my-lambda-function'
        
        # Process event
        response = lambda_handler(event, context)
        
        # Validate response
        assert response['statusCode'] == 200
        assert response['headers']['Content-Type'] == 'application/json'
        assert response['headers']['X-Request-ID'] == 'api-req-456'
        
        body = json.loads(response['body'])
        assert body['method'] == 'POST'
        assert body['path'] == '/api/users'
        assert body['body']['name'] == 'Alice Smith'
        assert body['requestId'] == 'api-req-456'
        assert body['functionName'] == 'my-lambda-function'
    
    def test_end_to_end_sqs_flow(self):
        """Test complete SQS message processing flow"""
        # Simulate SQS event with multiple messages
        messages = [
            {'orderId': '123', 'status': 'pending'},
            {'orderId': '456', 'status': 'processing'},
            {'orderId': '789', 'status': 'completed'}
        ]
        
        event = {
            'Records': [
                {
                    'messageId': f'msg-{i}',
                    'body': json.dumps(msg),
                    'attributes': {
                        'ApproximateReceiveCount': '1'
                    }
                }
                for i, msg in enumerate(messages)
            ]
        }
        
        # Create mock context
        context = Mock()
        context.request_id = 'sqs-req-789'
        context.function_name = 'my-lambda-function'
        
        # Process event
        response = lambda_handler(event, context)
        
        # Validate response
        assert response['statusCode'] == 200
        body = json.loads(response['body'])
        assert body['recordCount'] == 3
        assert 'Processed 3 SQS messages' in body['message']