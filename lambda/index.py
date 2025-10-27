import json
import os
import logging
from typing import Dict, Any, Optional

# Configure logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

class LambdaProcessor:
    """
    Business logic processor for Lambda function.
    Separated for better testability.
    """
    
    def __init__(self, environment: Optional[str] = None):
        """Initialize the processor with environment configuration."""
        self.environment = environment or os.environ.get('ENVIRONMENT', 'development')
        self.log_level = os.environ.get('LOG_LEVEL', 'INFO')
        logger.setLevel(self.log_level)
    
    def validate_event(self, event: Dict[str, Any]) -> bool:
        """
        Validate the incoming event structure.
        
        Args:
            event: The event to validate
            
        Returns:
            bool: True if valid, raises ValueError if invalid
        """
        if not isinstance(event, dict):
            raise ValueError("Event must be a dictionary")
        
        # Add custom validation logic here
        if 'httpMethod' in event:
            # API Gateway event validation
            if event.get('httpMethod') not in ['GET', 'POST', 'PUT', 'DELETE', 'PATCH']:
                raise ValueError(f"Invalid HTTP method: {event.get('httpMethod')}")
        
        return True
    
    def process_event(self, event: Dict[str, Any]) -> Dict[str, Any]:
        """
        Process the incoming event and return response data.
        
        Args:
            event: The event to process
            
        Returns:
            dict: Processed response data
        """
        # Validate event
        self.validate_event(event)
        
        # Extract data based on event type
        if 'httpMethod' in event:
            return self._process_api_gateway_event(event)
        elif 'Records' in event:
            return self._process_sqs_event(event)
        else:
            return self._process_direct_invocation(event)
    
    def _process_api_gateway_event(self, event: Dict[str, Any]) -> Dict[str, Any]:
        """Process API Gateway events."""
        method = event.get('httpMethod', 'UNKNOWN')
        path = event.get('path', '/')
        body = event.get('body', '')
        
        # Parse body if it's JSON
        parsed_body = None
        if body:
            try:
                parsed_body = json.loads(body)
            except json.JSONDecodeError:
                parsed_body = body
        
        return {
            'message': f'Processed {method} request to {path}',
            'method': method,
            'path': path,
            'body': parsed_body,
            'environment': self.environment
        }
    
    def _process_sqs_event(self, event: Dict[str, Any]) -> Dict[str, Any]:
        """Process SQS events."""
        records = event.get('Records', [])
        processed_count = 0
        
        for record in records:
            # Process each SQS message
            message_body = record.get('body', '')
            logger.info(f"Processing SQS message: {message_body}")
            processed_count += 1
        
        return {
            'message': f'Processed {processed_count} SQS messages',
            'recordCount': processed_count,
            'environment': self.environment
        }
    
    def _process_direct_invocation(self, event: Dict[str, Any]) -> Dict[str, Any]:
        """Process direct Lambda invocations."""
        return {
            'message': 'Lambda function executed successfully',
            'environment': self.environment,
            'eventData': event
        }

def create_response(status_code: int, body: Dict[str, Any], 
                    headers: Optional[Dict[str, str]] = None,
                    request_id: Optional[str] = None) -> Dict[str, Any]:
    """
    Create a standardized Lambda response.
    
    Args:
        status_code: HTTP status code
        body: Response body as dictionary
        headers: Optional headers
        request_id: Optional request ID
        
    Returns:
        dict: Formatted Lambda response
    """
    default_headers = {
        'Content-Type': 'application/json'
    }
    
    if request_id:
        default_headers['X-Request-ID'] = request_id
    
    if headers:
        default_headers.update(headers)
    
    return {
        'statusCode': status_code,
        'headers': default_headers,
        'body': json.dumps(body)
    }

def lambda_handler(event, context):
    """
    AWS Lambda function handler.
    
    Args:
        event: Event data passed to the function
        context: Runtime information about the Lambda function
    
    Returns:
        dict: Response with status code and body
    """
    request_id = getattr(context, 'request_id', 'unknown')
    function_name = getattr(context, 'function_name', 'unknown')
    
    try:
        # Log the incoming event
        logger.info(f"Received event: {json.dumps(event)}")
        logger.info(f"Function: {function_name}, RequestId: {request_id}")
        
        # Initialize processor and process event
        processor = LambdaProcessor()
        response_data = processor.process_event(event)
        
        # Add metadata
        response_data['requestId'] = request_id
        response_data['functionName'] = function_name
        
        # Return successful response
        return create_response(
            status_code=200,
            body=response_data,
            request_id=request_id
        )
        
    except ValueError as e:
        logger.warning(f"Validation error: {str(e)}")
        return create_response(
            status_code=400,
            body={
                'error': 'Bad Request',
                'message': str(e)
            },
            request_id=request_id
        )
        
    except Exception as e:
        logger.error(f"Error processing request: {str(e)}", exc_info=True)
        return create_response(
            status_code=500,
            body={
                'error': 'Internal server error',
                'message': str(e)
            },
            request_id=request_id
        )
