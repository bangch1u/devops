# DevOps Infrastructure Bootstrap

Bộ khung tự động hóa giúp khởi tạo, cấu hình và triển khai nhanh một máy chủ Cloud (Ubuntu / Debian / RHEL / Rocky / AlmaLinux) chỉ trong vài phút bằng Bash Script và Docker Compose.

## Cấu trúc dự án

```text
devops-infrastructure/
│
├── scripts/
│   ├── install-git.sh         # Cài đặt Git và các gói cơ bản
│   ├── install-docker.sh      # Cài đặt Docker Engine, Compose & tạo mạng devops-net
│   ├── install-portainer.sh   # Khởi chạy Portainer CE quản lý container qua Web UI
│   ├── setup-nginx.sh         # Kiểm tra cấu hình và chạy Nginx Reverse Proxy
│   └── deploy-app.sh          # Triển khai ứng dụng theo môi trường (dev / production)
│
├── docker/
│   ├── portainer/
│   │   └── compose.yaml       # Docker Compose cho Portainer CE
│   └── nginx/
│       └── compose.yaml       # Docker Compose cho Nginx Reverse Proxy
│
├── configs/
│   ├── nginx/
│   │   ├── nginx.conf         # Cấu hình chính tối ưu cho Nginx
│   │   └── conf.d/
│   │       └── default.conf   # Cấu hình Reverse Proxy & /health endpoint
│   └── monitoring/
│       └── prometheus.yml     # Cấu hình mẫu cho hệ thống giám sát
│
├── environments/
│   ├── dev/
│   │   ├── .env.example       # Biến môi trường mẫu cho Dev
│   │   └── compose.yaml       # Compose triển khai ứng dụng Dev
│   └── production/
│       ├── .env.example       # Biến môi trường mẫu cho Production
│       └── compose.yaml       # Compose triển khai ứng dụng Production
│
└── README.md
```

## Hướng dẫn chạy nhanh trên Cloud Server mới

### 1. Tải dự án và cấp quyền thực thi

```bash
git clone https://github.com/bangch1u/devops.git
cd devops/devops-infrastructure
chmod +x scripts/*.sh
```

*(Nếu máy chủ chưa có Git, bạn có thể copy file `scripts/install-git.sh` lên hoặc chạy trực tiếp nội dung của nó trước).*

### 2. Chạy tuần tự các bước khởi tạo hạ tầng

```bash
# Bước 1: Cài đặt Git & công cụ cơ bản
./scripts/install-git.sh

# Bước 2: Cài đặt Docker, Docker Compose & tạo mạng chung (devops-net)
./scripts/install-docker.sh

# Bước 3: Cài đặt giao diện quản trị Portainer (mặc định cổng HTTPS 9443)
./scripts/install-portainer.sh

# Bước 4: Thiết lập Nginx Reverse Proxy (cổng 80/443)
./scripts/setup-nginx.sh
```

### 3. Cấu hình và triển khai ứng dụng

Sao chép và chỉnh sửa biến môi trường phù hợp cho môi trường cần deploy:

```bash
cp environments/production/.env.example environments/production/.env
nano environments/production/.env
```

Sau đó chạy lệnh triển khai:

```bash
# Triển khai môi trường production (mặc định)
./scripts/deploy-app.sh production

# Hoặc triển khai môi trường dev
./scripts/deploy-app.sh dev
```

## Lưu ý vận hành

- **Docker Network chung**: Tất cả container hạ tầng (`nginx-proxy`, `portainer`) và ứng dụng đều kết nối vào mạng `devops-net`, giúp Nginx gọi thẳng tới container theo `container_name` mà không cần mở port ứng dụng ra ngoài Internet trên `production`.
- **SSL / HTTPS**: Đặt chứng chỉ SSL vào `configs/nginx/certs/` và cập nhật block `listen 443 ssl;` trong `configs/nginx/conf.d/default.conf`.
- **Kiểm tra trạng thái Nginx**: Gọi `curl http://localhost/health` (trả về `OK`).
