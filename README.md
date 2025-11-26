# 텍스트 마이닝 프로젝트 / Text Mining Project

한국어 및 영문 텍스트 마이닝, 단어 빈도 분석, 워드클라우드 생성, 네트워크 분석을 위한 R 스크립트 모음입니다.

A collection of R scripts for Korean and English text mining, word frequency analysis, word cloud generation, and network analysis.

## 📁 프로젝트 구조 / Project Structure

```
inyunsul/
├── data/                           # 분석할 텍스트 데이터 파일
│   ├── speech_moon.txt            # 한국어 텍스트 샘플 (사용자가 추가)
│   ├── english_text.txt           # 영문 텍스트 샘플 (사용자가 추가)
│   └── ipsi.csv                   # CSV 데이터 (선택사항)
├── scripts/                        # R 스크립트 모음
│   ├── install_packages.R         # 필수 패키지 설치 스크립트
│   ├── korean_text_mining.R       # 한국어 텍스트 마이닝
│   ├── english_text_mining.R      # 영문 텍스트 마이닝
│   └── network_analysis.R         # 네트워크 분석
├── output/                         # 분석 결과 출력 폴더
│   ├── plots/                     # 그래프 이미지
│   ├── wordclouds/                # 워드클라우드 이미지
│   ├── *.csv                      # 분석 결과 데이터
└── docs/                           # 문서 및 참고자료
```

## 🚀 시작하기 / Getting Started

### 1. 필수 요구사항 / Prerequisites

- R (버전 4.0 이상 권장)
- RStudio (선택사항, 권장)

### 2. 패키지 설치 / Package Installation

프로젝트를 처음 사용하는 경우, 다음 명령어로 필수 패키지를 설치하세요:

For first-time users, install required packages:

```r
# R 또는 RStudio에서 실행
source("scripts/install_packages.R")
```

설치되는 패키지 / Installed packages:
- `stringr` - 문자열 처리
- `dplyr` - 데이터 조작
- `tidytext` - 텍스트 마이닝
- `tidyr` - 데이터 정리
- `ggplot2` - 시각화
- `ggwordcloud` - 워드클라우드
- `tm` - 텍스트 마이닝
- `igraph` - 네트워크 분석
- `ggraph` - 네트워크 시각화
- `widyr` - 단어 쌍 분석

### 3. 데이터 준비 / Data Preparation

`data/` 폴더에 분석할 텍스트 파일을 추가하세요:

Add your text files to the `data/` folder:

- **한국어 텍스트**: `data/speech_moon.txt`
- **영문 텍스트**: `data/english_text.txt`
- **CSV 데이터**: `data/ipsi.csv` (선택사항)

## 📊 사용 방법 / Usage

### 한국어 텍스트 마이닝 / Korean Text Mining

```r
# R 또는 RStudio에서 실행
setwd("scripts")
source("korean_text_mining.R")
```

**기능 / Features:**
- 텍스트 전처리 (특수문자 제거, 공백 정리)
- 단어 토큰화 (띄어쓰기 기준)
- 단어 빈도 분석
- 상위 20개 단어 막대 그래프
- 워드클라우드 (기본형 및 컬러)

**출력 결과 / Output:**
- `output/plots/top20_barplot.png` - 상위 20개 단어 그래프
- `output/wordclouds/wordcloud_basic.png` - 기본 워드클라우드
- `output/wordclouds/wordcloud_color.png` - 컬러 워드클라우드
- `output/word_frequency.csv` - 단어 빈도 데이터
- `output/top20_words.csv` - 상위 20개 단어 데이터

### 영문 텍스트 마이닝 / English Text Mining

```r
# R 또는 RStudio에서 실행
setwd("scripts")
source("english_text_mining.R")
```

**기능 / Features:**
- 텍스트 전처리 (소문자 변환, 특수문자 제거)
- 불용어(stop words) 제거
- 단어 토큰화
- TF-IDF 분석
- 단어 빈도 분석 및 시각화
- 워드클라우드 생성

**출력 결과 / Output:**
- `output/plots/top20_english_barplot.png` - 상위 20개 단어 그래프
- `output/wordclouds/wordcloud_english_*.png` - 워드클라우드
- `output/word_frequency_english.csv` - 단어 빈도 데이터
- `output/tfidf_scores_english.csv` - TF-IDF 점수

### 네트워크 분석 / Network Analysis

```r
# R 또는 RStudio에서 실행
setwd("scripts")
source("network_analysis.R")
```

**기능 / Features:**
- 단어 동시 출현(co-occurrence) 분석
- 네트워크 그래프 생성
- 중심성 분석 (Degree, Betweenness, Closeness)
- 커뮤니티 탐지 (Louvain 알고리즘)
- 네트워크 시각화

**출력 결과 / Output:**
- `output/plots/network_basic.png` - 기본 네트워크 그래프
- `output/plots/network_centrality.png` - 중심성 반영 그래프
- `output/plots/network_community.png` - 커뮤니티 분석 그래프
- `output/word_pairs.csv` - 단어 쌍 동시 출현 데이터
- `output/centrality_*.csv` - 중심성 지표
- `output/network_communities.csv` - 커뮤니티 정보

## 📚 주요 분석 기법 / Key Analysis Methods

### 1. 텍스트 전처리 / Text Preprocessing
- 특수문자 제거
- 공백 정리
- 한글/영문만 추출
- 소문자 변환 (영문)

### 2. 토큰화 / Tokenization
- 단어 단위 토큰화
- 문장 단위 토큰화

### 3. 빈도 분석 / Frequency Analysis
- 단어 출현 빈도 계산
- 상위 빈도 단어 추출
- TF-IDF 분석 (영문)

### 4. 시각화 / Visualization
- 막대 그래프 (Bar chart)
- 워드클라우드 (Word cloud)
- 네트워크 그래프 (Network graph)

### 5. 네트워크 분석 / Network Analysis
- 동시 출현 분석
- 중심성 지표 계산
- 커뮤니티 탐지

## 🔧 커스터마이징 / Customization

### 워드클라우드 색상 변경 / Change Word Cloud Colors

`korean_text_mining.R` 또는 `english_text_mining.R`에서:

```r
scale_color_gradient(low = "#66aaf2",     # 최소 빈도 색깔
                     high = "#004EA1")    # 최고 빈도 색깔
```

### 네트워크 레이아웃 변경 / Change Network Layout

`network_analysis.R`에서:

```r
# 현재: Fruchterman-Reingold
ggraph(graph, layout = "fr")

# 다른 옵션:
# ggraph(graph, layout = "kk")  # Kamada-Kawai
# ggraph(graph, layout = "circle")  # 원형
# ggraph(graph, layout = "tree")  # 트리형
```

### 분석 단어 수 조정 / Adjust Number of Words

```r
# 상위 20개 대신 30개
top30 <- word_space %>% head(30)

# 네트워크에서 상위 100개 관계
top_pairs <- word_pairs %>% head(100)
```

## 📖 참고자료 / References

### 한국어 텍스트 마이닝 / Korean Text Mining
- [Do it! 쉽게 배우는 R 텍스트 마이닝](https://github.com/youngwoos/Doit_textmining)
- [tidytext 패키지 문서](https://www.tidytextmining.com/)

### 네트워크 분석 / Network Analysis
- [igraph 패키지 문서](https://igraph.org/r/)
- [ggraph 패키지 문서](https://ggraph.data-imaginist.com/)

## 🤝 기여 / Contributing

프로젝트 개선을 위한 제안이나 버그 리포트는 언제나 환영합니다!

Suggestions and bug reports are always welcome!

## 📝 라이선스 / License

이 프로젝트는 교육 목적으로 제공됩니다.

This project is provided for educational purposes.

## ⚠️ 문제 해결 / Troubleshooting

### 인코딩 오류 / Encoding Errors

한글이 깨지는 경우:

```r
# Windows
Sys.setlocale("LC_ALL", "Korean")

# Mac/Linux
Sys.setlocale("LC_ALL", "ko_KR.UTF-8")
```

### 폰트 문제 / Font Issues

한글 폰트가 표시되지 않는 경우:

```r
# 시스템 폰트 확인
library(showtext)
showtext_auto()
```

### 메모리 부족 / Out of Memory

대용량 텍스트 처리 시:

```r
# 메모리 제한 늘리기
memory.limit(size = 8000)  # Windows only
```

## 📧 문의 / Contact

질문이나 문의사항이 있으시면 이슈를 등록해주세요.

For questions or inquiries, please create an issue.

---

**마지막 업데이트 / Last Updated**: 2025-11-26
