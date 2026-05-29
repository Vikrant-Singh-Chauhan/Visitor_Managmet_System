import ssl
import urllib3

ssl._create_default_https_context = ssl._create_unverified_context
urllib3.disable_warnings()

from flask import Flask, request, jsonify
import boto3
import base64
import io

try:
    from PIL import Image
    PIL_AVAILABLE = True
except ImportError:
    PIL_AVAILABLE = False

app = Flask(__name__)

def compress_image(image_bytes):
    if not PIL_AVAILABLE:
        return image_bytes
    try:
        img = Image.open(io.BytesIO(image_bytes))
        max_size = (800, 800)
        img.thumbnail(max_size, Image.LANCZOS)
        output = io.BytesIO()
        img.save(output, format='JPEG', quality=70)
        return output.getvalue()
    except Exception:
        return image_bytes

def get_client(headers):
    return boto3.client(
        'rekognition',
        region_name=headers.get('x-aws-region', 'ap-south-1'),
        aws_access_key_id=headers.get('x-aws-key'),
        aws_secret_access_key=headers.get('x-aws-secret'),
        verify=False
    )

@app.route('/create-collection', methods=['POST'])
def create_collection():
    try:
        data = request.get_json()
        client = get_client(request.headers)
        client.create_collection(CollectionId=data['CollectionId'])
        return jsonify({'success': True, 'message': 'Collection created'})
    except Exception as e:
        error_msg = str(e)
        if 'ResourceAlreadyExistsException' in error_msg:
            return jsonify({'success': True, 'message': 'Collection already exists'})
        return jsonify({'success': False, 'error': error_msg}), 500

@app.route('/register-face', methods=['POST'])
def register_face():
    try:
        data = request.get_json()
        client = get_client(request.headers)
        image_bytes = base64.b64decode(data['ImageBase64'])
        image_bytes = compress_image(image_bytes)
        result = client.index_faces(
            CollectionId=data['CollectionId'],
            Image={'Bytes': image_bytes},
            ExternalImageId=data['VisitorNo'],
            MaxFaces=1,
            QualityFilter='AUTO',
            DetectionAttributes=[]
        )
        face_id = ''
        if result.get('FaceRecords'):
            face_id = result['FaceRecords'][0]['Face']['FaceId']
        return jsonify({'success': True, 'FaceId': face_id})
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500

@app.route('/search-face', methods=['POST'])
def search_face():
    try:
        data = request.get_json()
        client = get_client(request.headers)
        image_bytes = base64.b64decode(data['ImageBase64'])
        image_bytes = compress_image(image_bytes)
        result = client.search_faces_by_image(
            CollectionId=data['CollectionId'],
            Image={'Bytes': image_bytes},
            MaxFaces=1,
            FaceMatchThreshold=70
        )
        matches = result.get('FaceMatches', [])
        if matches:
            best = matches[0]
            return jsonify({
                'success': True,
                'found': True,
                'VisitorNo': best['Face']['ExternalImageId'],
                'Confidence': best['Similarity']
            })
        else:
            return jsonify({'success': True, 'found': False})
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500

@app.route('/health', methods=['GET'])
def health():
    return jsonify({'status': 'running'})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=3000, debug=True)