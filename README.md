# iPhone HEIC to JPEG Converter

AirDrop으로 받은 iPhone 사진(`.HEIC`, `.HEIF`)을 macOS에서 JPEG으로 바꾸는 작은 변환 도구입니다. macOS 기본 명령인 `sips`를 사용하므로 별도 설치가 필요 없습니다.

## 제일 간단한 사용법

```sh
chmod +x convert scripts/heic-to-jpeg.zsh
./convert
```

`./convert`는 `~/Downloads` 폴더에 있는 `.HEIC`, `.HEIF` 파일을 찾아서 같은 폴더에 `.jpg`로 저장합니다. 원본 HEIC 파일은 삭제하지 않습니다.

## 다른 위치 변환

```sh
./convert ~/Pictures
```

특정 파일만 바꾸려면:

```sh
./convert ~/Downloads/IMG_0001.HEIC
```

하위 폴더까지 스캔하고 결과를 별도 폴더에 저장하려면:

```sh
./convert -r -o ~/Pictures/JPEG ~/Downloads
```

## 옵션

```text
-o, --output DIR      JPEG 저장 위치 지정
-q, --quality 0-100   JPEG 품질 지정, 기본값 90
-r, --recursive       폴더 하위까지 검색
--replace             변환 후 원본 HEIC/HEIF 삭제
```

원본을 유지하는 기본 동작이 안전합니다. 원본 삭제가 필요할 때만 `--replace`를 사용하세요.
