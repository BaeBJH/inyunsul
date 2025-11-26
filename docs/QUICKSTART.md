# 빠른 시작 가이드 / Quick Start Guide

텍스트 마이닝을 처음 시작하는 분들을 위한 간단한 가이드입니다.

A simple guide for those new to text mining.

## 🏃 5분 안에 시작하기 / Get Started in 5 Minutes

### 1단계: R 설치 확인 / Step 1: Check R Installation

R 콘솔을 열고 다음을 실행하세요:

```r
# R 버전 확인
R.version.string
```

### 2단계: 패키지 설치 / Step 2: Install Packages

```r
# 프로젝트 루트 디렉토리에서
setwd("/path/to/inyunsul")
source("scripts/install_packages.R")
```

### 3단계: 데이터 준비 / Step 3: Prepare Data

`data/` 폴더에 텍스트 파일을 추가합니다:

**한국어 예시** (`data/speech_moon.txt`):
```
안녕하세요 여러분
대한민국은 민주공화국입니다
우리는 함께 성장하고 있습니다
미래를 위해 노력합시다
```

**영문 예시** (`data/english_text.txt`):
```
Hello everyone
Welcome to text mining
This is a sample text
We will analyze this data
```

### 4단계: 분석 실행 / Step 4: Run Analysis

#### 한국어 텍스트 마이닝

```r
setwd("scripts")
source("korean_text_mining.R")
```

#### 영문 텍스트 마이닝

```r
setwd("scripts")
source("english_text_mining.R")
```

#### 네트워크 분석

```r
setwd("scripts")
source("network_analysis.R")
```

### 5단계: 결과 확인 / Step 5: Check Results

`output/` 폴더에서 결과를 확인하세요:

```
output/
├── plots/                  # 그래프
├── wordclouds/            # 워드클라우드
└── *.csv                  # 데이터
```

## 📊 예제 워크플로우 / Example Workflow

### 연설문 분석 예제 / Speech Analysis Example

```r
# 1. 패키지 로드
library(stringr)
library(dplyr)
library(tidytext)
library(ggplot2)

# 2. 텍스트 읽기
text <- readLines("data/speech_moon.txt", encoding = "UTF-8")

# 3. 전처리
text_clean <- text %>%
  str_replace_all("[^가-힣]", " ") %>%
  str_squish()

# 4. 데이터프레임 변환
text_df <- tibble(text = text_clean)

# 5. 토큰화
words <- text_df %>%
  unnest_tokens(word, text)

# 6. 빈도 분석
word_freq <- words %>%
  filter(str_count(word) > 1) %>%
  count(word, sort = TRUE)

# 7. 시각화
top20 <- word_freq %>% head(20)

ggplot(top20, aes(x = reorder(word, n), y = n)) +
  geom_col() +
  coord_flip() +
  labs(title = "상위 20개 단어")
```

## 🎯 자주 하는 실수 / Common Mistakes

### 1. 인코딩 문제 / Encoding Issues

❌ **잘못된 예**:
```r
text <- readLines("data/speech_moon.txt")  # 인코딩 지정 안 함
```

✅ **올바른 예**:
```r
text <- readLines("data/speech_moon.txt", encoding = "UTF-8")
```

### 2. 경로 문제 / Path Issues

❌ **잘못된 예**:
```r
# 스크립트 폴더에 있을 때
readLines("data/speech_moon.txt")  # 경로 오류
```

✅ **올바른 예**:
```r
# 상대 경로 사용
readLines("../data/speech_moon.txt")
```

### 3. 한 글자 단어 필터링 누락 / Missing Single Character Filter

❌ **잘못된 예**:
```r
word_freq <- words %>% count(word, sort = TRUE)  # 한 글자 단어 포함
```

✅ **올바른 예**:
```r
word_freq <- words %>%
  filter(str_count(word) > 1) %>%  # 한 글자 단어 제거
  count(word, sort = TRUE)
```

## 💡 유용한 팁 / Useful Tips

### 1. 대용량 파일 처리 / Processing Large Files

```r
# 샘플링하여 처리
text <- readLines("data/large_file.txt", encoding = "UTF-8")
text_sample <- sample(text, size = 1000)  # 1000줄만 샘플링
```

### 2. 결과 저장 / Saving Results

```r
# PNG로 저장
ggsave("my_plot.png", width = 10, height = 8, dpi = 300)

# CSV로 저장
write.csv(word_freq, "word_frequency.csv",
          row.names = FALSE, fileEncoding = "UTF-8")
```

### 3. 워드클라우드 커스터마이징 / Customizing Word Clouds

```r
# 색상 변경
scale_color_gradient(low = "blue", high = "red")

# 크기 조정
scale_radius(limits = c(3, NA), range = c(5, 50))

# 시드 값 변경 (레이아웃)
geom_text_wordcloud(seed = 9999)
```

## 🔍 다음 단계 / Next Steps

1. **고급 분석 기법 학습**
   - TF-IDF 분석
   - 감성 분석 (Sentiment Analysis)
   - 주제 모델링 (Topic Modeling)

2. **시각화 개선**
   - 인터랙티브 그래프 (plotly)
   - 대시보드 제작 (Shiny)

3. **자동화**
   - R Markdown으로 리포트 생성
   - 배치 처리 스크립트 작성

## 📚 추천 학습 자료 / Recommended Resources

### 한국어 자료
- Do it! 쉽게 배우는 R 텍스트 마이닝
- R을 활용한 데이터 과학

### 영문 자료
- Text Mining with R: A Tidy Approach
- R for Data Science

### 온라인 코스
- Coursera: Text Mining and Analytics
- DataCamp: Text Mining with R

## ❓ FAQ

### Q: 한글이 깨져요
A: UTF-8 인코딩으로 파일을 저장하고, `encoding = "UTF-8"` 옵션을 사용하세요.

### Q: 워드클라우드에 글자가 안 보여요
A: 빈도수가 너무 낮은 단어는 표시되지 않습니다. `scale_radius`의 `limits` 값을 조정하세요.

### Q: 메모리 부족 오류가 나요
A: 데이터를 샘플링하거나 메모리 제한을 늘리세요.

### Q: 패키지 설치 오류가 나요
A: R을 최신 버전으로 업데이트하고, 관리자 권한으로 실행하세요.

---

**도움이 필요하시면 / Need Help?**
- 이슈 등록: GitHub Issues
- 문서 참고: README.md
