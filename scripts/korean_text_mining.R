# 한국어 텍스트 마이닝 스크립트
# Korean Text Mining Script

# 필수 패키지 로드 / Load required packages
library(stringr)
library(dplyr)
library(tidytext)
library(ggplot2)
library(ggwordcloud)

# 1. 텍스트 파일 읽기 / Read text file
# 데이터 파일 경로 설정
data_file <- "../data/speech_moon.txt"

if (!file.exists(data_file)) {
  stop("데이터 파일이 없습니다. data/ 폴더에 speech_moon.txt 파일을 넣어주세요.")
}

raw_moon <- readLines(data_file, encoding = "UTF-8")
head(raw_moon)

# 2. 텍스트 전처리 / Text preprocessing
# 예시: 특수문자 제거
txt <- "치킨은!! 맛있다. xyz 정말 맛있다!@#"
txt_clean <- str_replace_all(string = txt, pattern = "[^가-힣]", replacement = " ")
cat("전처리 예시:\n원본:", txt, "\n정제:", txt_clean, "\n\n")

# 한글만 추출 (영문, 숫자, 특수문자 제거)
moon <- raw_moon %>%
  str_replace_all("[^가-힣]", " ")
head(moon)

# 중복 공백 제거
txt1 <- str_replace_all(string = txt, pattern = "[^가-힣]", replacement = " ")
txt1 <- str_squish(txt1)

moon <- moon %>% str_squish()
head(moon)

# 3. 데이터프레임 변환 / Convert to tibble
moon <- as_tibble(moon)
head(moon)

# 4. 토큰화 예시 / Tokenization examples
# 문장 단위 토큰화
text <- tibble(value = "대한민국은 민주공화국이다. 대한민국의 주권은 국민에게 있고, 모든 권력은 국민으로부터 나온다.")

text %>%
  unnest_tokens(input = value,        # 토큰화할 텍스트
                output = word,        # 출력 변수명
                token = "sentences")  # 문장 기준

# 단어 단위 토큰화 (띄어쓰기 기준)
text %>%
  unnest_tokens(input = value,
                output = word,
                token = "words")      # 단어 띄어쓰기 기준

# 5. 실제 데이터 토큰화 / Tokenize actual data
word_space <- moon %>%
  unnest_tokens(input = value,
                output = word,
                token = "words")

# 6. 단어 빈도 분석 / Word frequency analysis
word_space <- word_space %>%
  count(word, sort = TRUE)

# 한 글자 단어 제거 (Filter out single character words)
word_space <- word_space %>%
  filter(str_count(word) > 1)

print(word_space)

# 7. 상위 20개 단어 추출 / Extract top 20 words
top20 <- word_space %>% head(20)
print(top20)

# 8. 막대 그래프 생성 / Create bar chart
p1 <- ggplot(top20, aes(x = reorder(word, n), y = n)) +
  geom_col(fill = "#4472C4") +
  coord_flip() +
  geom_text(aes(label = n), hjust = -0.3) +
  labs(title = "상위 20개 단어 빈도",
       subtitle = "한국어 텍스트 마이닝",
       x = NULL,
       y = "빈도") +
  theme_minimal() +
  theme(title = element_text(size = 13),
        plot.title = element_text(face = "bold"))

# 그래프 저장
ggsave("../output/plots/top20_barplot.png", p1, width = 10, height = 8, dpi = 300)
print(p1)

# 9. 워드클라우드 생성 / Create word cloud
# 기본 워드클라우드
p2 <- ggplot(word_space, aes(label = word, size = n)) +
  geom_text_wordcloud(seed = 1234) +
  scale_radius(limits = c(3, NA),     # 최소, 최대 단어 빈도
               range = c(3, 30)) +    # 최소, 최대 글자 크기
  theme_minimal()

ggsave("../output/wordclouds/wordcloud_basic.png", p2, width = 12, height = 10, dpi = 300)
print(p2)

# 컬러 워드클라우드
p3 <- ggplot(word_space,
             aes(label = word,
                 size = n,
                 col = n)) +                     # 빈도에 따라 색깔 표현
  geom_text_wordcloud(seed = 1234) +
  scale_radius(limits = c(3, NA),
               range = c(3, 30)) +
  scale_color_gradient(low = "#66aaf2",     # 최소 빈도 색깔
                       high = "#004EA1") +  # 최고 빈도 색깔
  theme_minimal()

ggsave("../output/wordclouds/wordcloud_color.png", p3, width = 12, height = 10, dpi = 300)
print(p3)

# 10. 결과 저장 / Save results
write.csv(word_space, "../output/word_frequency.csv", row.names = FALSE, fileEncoding = "UTF-8")
write.csv(top20, "../output/top20_words.csv", row.names = FALSE, fileEncoding = "UTF-8")

cat("\n분석 완료! 결과는 output/ 폴더에 저장되었습니다.\n")
cat("- 막대 그래프: output/plots/top20_barplot.png\n")
cat("- 워드클라우드: output/wordclouds/wordcloud_basic.png, wordcloud_color.png\n")
cat("- 단어 빈도 데이터: output/word_frequency.csv, top20_words.csv\n")
