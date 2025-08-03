from flask import Flask, request, jsonify, request, send_from_directory
from flask_cors import CORS
import requests
import os
import torch
from torch import nn
from torchvision.transforms import Compose, Resize, ToTensor, Normalize
from PIL import Image
from urllib.parse import unquote
import clip
import torch
from flask import make_response
from flask import send_file
import io
app = Flask(__name__)
CORS(app)

# 임시 사용자 데이터베이스 (테스트용)
users = []  # 회원 정보 저장
# 파일 상단에 추가
schedules = []  # 스케줄 데이터 저장

# 회원가입 엔드포인트
@app.route('/signup', methods=['POST'])
def signup():
    data = request.json
    username = data.get("username")
    password = data.get("password")
    name = data.get("name")
    email = data.get("email")

    # 이미 존재하는 사용자 확인
    if any(user['username'] == username for user in users):
        return jsonify({"message": "User already exists"}), 409

    # 새 사용자 추가
    users.append({"username": username, "password": password, "name": name, "email":email})
    print("Current users:", users)  # 디버깅용 출력
    return jsonify({"message": "Signup successful"}), 200


# 로그인 엔드포인트
@app.route('/login', methods=['POST'])
def login():
    data = request.json
    username = data.get("username")
    password = data.get("password")

    # 사용자 검증
    user = next((u for u in users if u["username"] == username and u["password"] == password), None)

    if user:
        return jsonify({"message": "Login successful", "username": username, "name":user["name"],"email":user["email"]}), 200
    else:
        return jsonify({"message": "Invalid credentials"}), 401

@app.route('/schedule', methods=['POST'])
def add_schedule():
    print("Request received at /schedule")  # 로그 추가
    print(request.json)
    data = request.json
    schedule = {
        "id": len(schedules) + 1,  # 고유 ID 추가
        "username": data.get("username"),
        "name": data.get("name"),
        "hour": data.get("hour"),
        "minute": data.get("minute"),
        "period": data.get("period"),
        "completed": False  # 기본값으로 완료 상태는 False
    }
    schedules.append(schedule)
    print(data.get("username"),data.get("name"),data.get("hour"),data.get("minute"),data.get("period")); #서버로부터 정상적으로 데이터를 받아오는지 확인
    return jsonify(schedule), 200

@app.route('/schedule', methods=['GET'])
def get_schedules():
    return jsonify({"schedules": schedules}), 200

@app.route('/schedule/<int:schedule_id>', methods=['PATCH'])
def update_schedule(schedule_id):
    data = request.json
    for schedule in schedules:
        if schedule['id'] == schedule_id:
            schedule['completed'] = data.get("completed", schedule["completed"])
            return jsonify(schedule), 200
    return jsonify({"message": "Schedule not found"}), 404

@app.route('/schedule/<int:schedule_id>', methods=['DELETE'])
def delete_schedule(schedule_id):
    global schedules
    schedules = [s for s in schedules if s["id"] != schedule_id]
    return jsonify({"message": "Schedule deleted"}), 200

@app.route('/profile/<username>', methods=['GET'])
def get_profile(username):
    user = next((u for u in users if u['username'] == username), None)
    if not user:
        return jsonify({"message": "User not found"}), 404
    return jsonify(user), 200

@app.route('/profile/<username>', methods=['PATCH'])
def update_profile(username):
    user = next((u for u in users if u['username'] == username), None)
    if not user:
        return jsonify({"message": "User not found"}), 404

    data = request.json
    user['name'] = data.get('name', user['name'])
    user['email'] = data.get('email', user['email'])
    user['conditions'] = data.get('conditions', user.get('conditions', ''))
    user['allergies'] = data.get('allergies', user.get('allergies', ''))
    user['medications'] = data.get('medications', user.get('medications', ''))

    return jsonify({"message": "Profile updated successfully"}), 200

@app.route('/get_drug_info', methods=['GET'])
 #/get_drug_info라는 경로로 GET 요청을 받을 수 있도록 Flask에 엔드포인트를 정의
def get_drug_info():
    item_name = request.args.get('itemName')  # itemName을 쿼리 파라미터로 받음
    entp_name = request.args.get('entpName')  # entpName을 쿼리 파라미터로 받음
    #요청 URL에 있는 itemName과 entpName 쿼리 파라미터를 받아온다
    
    service_key = "1qmjR6HHdMLpQK7wYEjNVyMvrs4BfZK5mG351CdnTEaCwVxpiLXMtVd4Q1puHT7PFUhgV517zXbZg4SeD6l7gQ=="
    base_url = "http://apis.data.go.kr/1471000/DrbEasyDrugInfoService/getDrbEasyDrugList"
 
    # API 요청 파라미터 설정
    params = {
        "serviceKey": service_key,
        "pageNo": "1",
        "numOfRows": "100",
        #pageNo, numOfRows-> 페이지 번호와 한 페이지에 표시할 결과 수를 설정
        "type": "json",  # Get JSON format response
    }
    
    if item_name:
        params["itemName"] = item_name  # 제품명을 params에 추가
    if entp_name:
        params["entpName"] = entp_name  # 업체명을 params에 추가

    response = requests.get(base_url, params=params) #requests.get을 사용해 외부 API에 GET 요청
    
    if response.status_code == 200:
        return jsonify(response.json())  # Return the API response as JSON
    else:
        return jsonify({"error": "Failed to fetch data", "status_code": response.status_code}), response.status_code

#-----------ai 검색------------------#
# 이미지 폴더 경로
IMAGE_FOLDER = r"C:\Users\IBDP\Downloads\gong\gong\lib\images"

# 의약품 API 정보
API_URL = "http://apis.data.go.kr/1471000/DrbEasyDrugInfoService/getDrbEasyDrugList"
API_KEY = "letSVEiyG/CaBDp3GKsJsKySvjaO2SyDaIF3CfgseBTmSKBLyzmtHVmDG7yJGUH4tUll7i7csuSeRwlCAWCZmw=="  # 실제 API 키 사용

# CustomCLIP 클래스 정의
class CustomCLIP(nn.Module):
    def __init__(self):
        super().__init__()
        self.clip_model, _ = clip.load("ViT-B/32", device="cpu")  # CLIP 모델 로드

    def encode_image(self, image):
        return self.clip_model.encode_image(image)

    def encode_text(self, text):
        return self.clip_model.encode_text(text)

# OpenAI CLIP 모델 로드
device = "cuda" if torch.cuda.is_available() else "cpu"
model, preprocess = clip.load("ViT-B/32", device=device)

# 저장된 가중치 로드
#이거 경로 수정해야함
model_path = r"C:\Users\IBDP\Downloads\gong\gong\lib\clip_model.pth"
model.load_state_dict(torch.load(model_path, map_location=device))
model.eval()  # 평가 모드로 전환
# 이미지 전처리 정의
image_transform = Compose([
    Resize((224, 224)),
    ToTensor(),
    Normalize((0.5, 0.5, 0.5), (0.5, 0.5, 0.5))
])

# 이미지 특징 추출 함수
def get_image_features(image_path):
    try:
        image = Image.open(image_path).convert("RGB")
        image_tensor = image_transform(image).unsqueeze(0)  # 배치 차원 추가
        with torch.no_grad():
            features = model.encode_image(image_tensor)
        return features / features.norm(dim=-1, keepdim=True)  # 정규화
    except Exception as e:
        print(f"Error loading image: {e}")
        return None

# 텍스트 특징 추출 함수
def get_text_features(text_queries):
    text_features = []
    for query in text_queries:
        with torch.no_grad():
            text_tensor = clip.tokenize([query])  # 텍스트 토큰화
            feature = model.encode_text(text_tensor)
            text_features.append(feature / feature.norm(dim=-1, keepdim=True))
    return torch.cat(text_features, dim=0)

# 의약품 API 데이터 가져오기
def fetch_medicine_info(item_name):
    params = {
        'serviceKey': API_KEY,
        'itemName': item_name,
        'type': 'json'
    }
    response = requests.get(API_URL, params=params)
    if response.status_code == 200:
        json_data = response.json()
        if 'body' in json_data and 'items' in json_data['body']:
            items = json_data['body']['items']
            if items:
                return items[0]
        return None
    else:
        print(f"API Error: {response.status_code}")
        return None

@app.route('/images/<path:filename>')
def get_image(filename):
    decoded_filename = unquote(filename)
    full_path = os.path.join(IMAGE_FOLDER, decoded_filename)
    print(f"Full image path: {full_path}")

    if os.path.exists(full_path):
        with Image.open(full_path) as img:
            img = img.resize((300, 300))  # 이미지 크기를 300x300으로 축소
            img_io = io.BytesIO()
            img.save(img_io, 'JPEG', quality=80)  # JPEG 포맷으로 압축
            img_io.seek(0)
            return send_file(img_io, mimetype='image/jpeg')

    return jsonify({'error': 'File not found'}), 404
    
@app.route('/search_images', methods=['POST'])
def search_images():
    try:
        data = request.json
        selected_shapes = data.get('shapes', [])
        selected_colors = data.get('colors', [])
        selected_formulations = data.get('formulations', [])

        text_queries = []
        if selected_shapes:
            text_queries.append(f"shape is {' '.join(selected_shapes)}")
        if selected_colors:
            text_queries.append(f"color is {' '.join(selected_colors)}")
        if selected_formulations:
            text_queries.append(f"formulation is {' '.join(selected_formulations)}")

        print(f"Generated text queries: {text_queries}")

        text_features = get_text_features(text_queries)

        image_files = [unquote(f) for f in os.listdir(IMAGE_FOLDER) if f.lower().endswith(('.png', '.jpg', '.jpeg'))]
        similar_images = []
        for image_file in image_files:
            image_path = os.path.join(IMAGE_FOLDER, image_file)
            image_features = get_image_features(image_path)
            if image_features is not None:
                similarity_scores = [torch.cosine_similarity(image_features, text_feature.unsqueeze(0)).item() for text_feature in text_features]
                average_similarity = sum(similarity_scores) / len(similarity_scores)
                if average_similarity > 0.44:
                    similar_images.append((image_file, average_similarity))
        
        similar_images = sorted(similar_images, key=lambda x: x[1], reverse=True)
        top_similar_images = [image[0] for image in similar_images[:100]]

        image_info = []
        for image_name in top_similar_images:
            item_name = image_name.split('.')[0]
            medicine_info = fetch_medicine_info(item_name)
            if medicine_info:
                image_info.append({
                    'image': image_name,
                    'medicine_info': medicine_info
                })

        return jsonify({"similar_images": image_info})

    except Exception as e:
        print(f"Error in search_images: {e}")
        return jsonify({"error": f"이미지 검색 중 오류 발생: {str(e)}"}), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001, debug=True, threaded=True)
