# ==============================================================================
# 1. 환경 설정 및 패키지 로딩
# ==============================================================================

# 작업 디렉토리 설정
setwd("C:/big7")

# 필요 패키지 설치 함수 (패키지가 없을 경우만 설치)
install_if_missing <- function(packages) {
  new_packages <- packages[!(packages %in% installed.packages()[,"Package"])]
  if(length(new_packages)) {
    install.packages(new_packages, dependencies = TRUE)
  }
}

# 필수 패키지 목록
required_packages <- c(
  "tidyverse",    # 데이터 처리 및 시각화
  "reshape2",     # 데이터 재구조화
  "dplyr",        # 데이터 조작
  "KoNLP",        # 한국어 자연어 처리
  "wordcloud2",   # 워드클라우드 생성
  "igraph",       # 네트워크 분석
  "tidygraph",    # tidy 형식의 그래프 처리
  "ggraph",       # ggplot2 기반 그래프 시각화
  "RColorBrewer", # 색상 팔레트
  "extrafont",    # 추가 폰트 지원
  "showtext"      # 한글 폰트 처리
)

# 패키지 설치
install_if_missing(required_packages)

# 패키지 로딩
suppressPackageStartupMessages({
  library(tidyverse)
  library(reshape2)
  library(dplyr)
  library(KoNLP)
  library(wordcloud2)
  library(igraph)
  library(tidygraph)
  library(ggraph)
  library(RColorBrewer)
  library(extrafont)
  library(showtext)
})

# 한글 폰트 설정 (시각화 품질 향상)
font_add_google("Noto Sans KR", "noto")
showtext_auto()

# KoNLP 사전 설정 (오류 처리 포함)
tryCatch({
  useNIADic()
  cat("✓ NIA 사전이 성공적으로 로드되었습니다.\n")
}, error = function(e) {
  cat("⚠ NIA 사전 로드 실패. 기본 사전을 사용합니다.\n")
  useSejongDic()
})

# ==============================================================================
# 2. 데이터 로딩 및 전처리
# ==============================================================================

# 텍스트 파일 읽기 함수 (인코딩 자동 감지)
read_text_file <- function(file_path) {
  tryCatch({
    # UTF-8로 먼저 시도
    text <- read_lines(file_path, locale = locale(encoding = "UTF-8"))
    cat(paste("✓", file_path, "파일을 성공적으로 읽었습니다. (UTF-8)\n"))
    return(text)
  }, error = function(e) {
    # EUC-KR로 재시도
    tryCatch({
      text <- read_lines(file_path, locale = locale(encoding = "EUC-KR"))
      cat(paste("✓", file_path, "파일을 성공적으로 읽었습니다. (EUC-KR)\n"))
      return(text)
    }, error = function(e2) {
      stop(paste("파일을 읽을 수 없습니다:", file_path))
    })
  })
}

# 메인 텍스트 파일 읽기
m <- read_text_file('mj.txt')

# 텍스트 전처리 함수
preprocess_text <- function(text) {
  text %>%
    str_replace_all("[^가-힣a-zA-Z0-9\\s]", " ") %>%  # 특수문자 제거
    str_replace_all("\\s+", " ") %>%                  # 연속 공백 제거
    str_trim()                                         # 앞뒤 공백 제거
}

# 전처리 적용
m_clean <- preprocess_text(m)

# ==============================================================================
# 3. 형태소 분석 및 명사 추출
# ==============================================================================

# 형태소 분석 실행 (오류 처리 포함)
analyze_pos <- function(text) {
  tryCatch({
    result <- SimplePos09(text)
    cat("✓ 형태소 분석이 완료되었습니다.\n")
    return(result)
  }, error = function(e) {
    cat("⚠ 형태소 분석 중 오류 발생. 대체 방법을 사용합니다.\n")
    # 대체 방법: extractNoun 사용
    return(extractNoun(text))
  })
}

mp <- analyze_pos(m_clean)

# 데이터프레임으로 변환
m_df <- mp %>%
  melt() %>%
  as_tibble() %>%
  select(value, L1) %>%
  rename(sentence_id = L1)

# 명사 추출 및 정제
extract_and_clean_nouns <- function(df) {
  df %>%
    mutate(noun = str_match(value, '([가-힣]+)/N')[, 2]) %>%
    na.omit() %>%
    filter(
      str_length(noun) >= 2,                    # 2글자 이상만 추출
      !noun %in% c("이것", "저것", "그것",      # 불용어 제거
                   "우리", "저희", "이번",
                   "다음", "이전", "모든",
                   "각종", "여러", "몇몇")
    )
}

m_df_clean <- extract_and_clean_nouns(m_df)

# ==============================================================================
# 4. 단어 빈도 분석
# ==============================================================================

# 단어 빈도 계산
word_freq <- m_df_clean %>%
  count(noun, sort = TRUE) %>%
  mutate(
    rank = row_number(),
    percent = n / sum(n) * 100
  )

# 상위 단어 출력
cat("\n=== 상위 20개 핵심 키워드 ===\n")
print(word_freq %>% head(20))

# 빈도 통계 요약
cat("\n=== 단어 빈도 통계 요약 ===\n")
cat(paste("총 고유 단어 수:", nrow(word_freq), "\n"))
cat(paste("총 단어 출현 횟수:", sum(word_freq$n), "\n"))
cat(paste("평균 단어 출현 횟수:", round(mean(word_freq$n), 2), "\n"))
cat(paste("중앙값 단어 출현 횟수:", median(word_freq$n), "\n"))

# ==============================================================================
# 5. 워드클라우드 생성 (향상된 버전)
# ==============================================================================

# 워드클라우드용 데이터 준비
wordcloud_data <- word_freq %>%
  filter(n >= 2) %>%  # 최소 2회 이상 출현 단어만
  head(100)           # 상위 100개 단어

# 색상 팔레트 설정
color_palette <- c("#FF6B6B", "#4ECDC4", "#45B7D1", "#96CEB4",
                   "#FFEAA7", "#DDA0DD", "#98D8C8", "#FFA07A")

# 워드클라우드 생성 (HTML 위젯)
wc1 <- wordcloud_data %>%
  wordcloud2(
    size = 0.7,
    color = rep(color_palette, length.out = nrow(wordcloud_data)),
    backgroundColor = "#FFFFFF",
    fontFamily = "Noto Sans KR",
    rotateRatio = 0.3,
    shape = "circle",
    minSize = 12
  )

# 워드클라우드 저장
htmlwidgets::saveWidget(wc1, "wordcloud_enhanced.html", selfcontained = TRUE)
cat("✓ 워드클라우드가 'wordcloud_enhanced.html'로 저장되었습니다.\n")

# ==============================================================================
# 6. 바이그램 분석 (연속 단어 쌍)
# ==============================================================================

# 바이그램 생성 함수
create_bigrams <- function(df) {
  df %>%
    arrange(sentence_id) %>%
    group_by(sentence_id) %>%
    mutate(
      next_noun = lead(noun),
      bigram = paste(noun, next_noun, sep = " → ")
    ) %>%
    ungroup() %>%
    filter(!is.na(next_noun)) %>%
    count(bigram, noun, next_noun, sort = TRUE)
}

# 바이그램 생성
bigram_df <- create_bigrams(m_df_clean)

# 상위 바이그램 출력
cat("\n=== 상위 20개 연속 단어 쌍 (바이그램) ===\n")
print(bigram_df %>% head(20))

# ==============================================================================
# 7. 네트워크 분석 및 시각화
# ==============================================================================

# 7.1 공출현 네트워크 구축
# ------------------------------------------------------------------------------

# 문장별 단어 그룹화
sentence_words <- m_df_clean %>%
  group_by(sentence_id) %>%
  summarise(words = list(unique(noun))) %>%
  ungroup()

# 공출현 매트릭스 생성 함수
create_cooccurrence_matrix <- function(sentence_words) {
  # 모든 고유 단어 추출
  all_words <- unique(unlist(sentence_words$words))
  n_words <- length(all_words)

  # 빈 매트릭스 초기화
  cooc_matrix <- matrix(0, nrow = n_words, ncol = n_words,
                        dimnames = list(all_words, all_words))

  # 공출현 횟수 계산
  for(words_list in sentence_words$words) {
    if(length(words_list) > 1) {
      for(i in 1:(length(words_list)-1)) {
        for(j in (i+1):length(words_list)) {
          word1 <- words_list[i]
          word2 <- words_list[j]
          cooc_matrix[word1, word2] <- cooc_matrix[word1, word2] + 1
          cooc_matrix[word2, word1] <- cooc_matrix[word2, word1] + 1
        }
      }
    }
  }

  return(cooc_matrix)
}

# 공출현 매트릭스 생성
cooc_matrix <- create_cooccurrence_matrix(sentence_words)

# 상위 빈도 단어만 선택 (네트워크 단순화)
top_words <- word_freq %>%
  head(30) %>%
  pull(noun)

cooc_matrix_filtered <- cooc_matrix[top_words, top_words]
diag(cooc_matrix_filtered) <- 0

# 7.2 네트워크 그래프 생성
# ------------------------------------------------------------------------------

# igraph 객체 생성
g <- graph_from_adjacency_matrix(
  cooc_matrix_filtered,
  mode = "undirected",
  weighted = TRUE,
  diag = FALSE
)

# 노드 속성 추가
V(g)$frequency <- word_freq %>%
  filter(noun %in% V(g)$name) %>%
  arrange(match(noun, V(g)$name)) %>%
  pull(n)

V(g)$rank <- word_freq %>%
  filter(noun %in% V(g)$name) %>%
  arrange(match(noun, V(g)$name)) %>%
  pull(rank)

# 엣지 필터링 (약한 연결 제거)
E(g)$weight_normalized <- E(g)$weight / max(E(g)$weight)
g <- delete_edges(g, E(g)[weight_normalized < 0.1])

# 7.3 네트워크 시각화 (ggraph)
# ------------------------------------------------------------------------------

# tidygraph 객체로 변환
tg <- as_tbl_graph(g)

# 레이아웃 설정
set.seed(123)  # 재현가능한 결과를 위한 시드 설정

# 기본 네트워크 플롯
p1 <- ggraph(tg, layout = 'fr') +  # Fruchterman-Reingold 레이아웃
  geom_edge_link(
    aes(width = weight, alpha = weight),
    color = "#666666",
    show.legend = FALSE
  ) +
  geom_node_point(
    aes(size = frequency, color = rank),
    alpha = 0.8
  ) +
  geom_node_text(
    aes(label = name),
    repel = TRUE,
    family = "noto",
    size = 3.5,
    color = "#333333"
  ) +
  scale_edge_width_continuous(range = c(0.5, 3)) +
  scale_edge_alpha_continuous(range = c(0.3, 0.8)) +
  scale_size_continuous(range = c(3, 15), name = "출현 빈도") +
  scale_color_gradient(low = "#FF6B6B", high = "#4ECDC4", name = "순위") +
  labs(
    title = "키워드 공출현 네트워크",
    subtitle = "단어 간 연결 강도와 중요도 시각화",
    caption = "노드 크기: 출현 빈도 | 엣지 굵기: 공출현 빈도"
  ) +
  theme_graph(
    background = "white",
    plot_margin = margin(10, 10, 10, 10)
  ) +
  theme(
    text = element_text(family = "noto"),
    plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
    plot.subtitle = element_text(size = 12, hjust = 0.5),
    plot.caption = element_text(size = 10, color = "#666666"),
    legend.position = "right"
  )

# 그래프 저장
ggsave("network_cooccurrence.png", p1, width = 12, height = 8, dpi = 300)
cat("✓ 공출현 네트워크가 'network_cooccurrence.png'로 저장되었습니다.\n")

# 7.4 바이그램 네트워크 시각화
# ------------------------------------------------------------------------------

# 상위 바이그램으로 그래프 생성
bigram_graph <- bigram_df %>%
  head(30) %>%
  select(noun, next_noun, n) %>%
  graph_from_data_frame(directed = TRUE)

# tidygraph로 변환
tg_bigram <- as_tbl_graph(bigram_graph)

# 바이그램 네트워크 플롯
p2 <- ggraph(tg_bigram, layout = 'kk') +  # Kamada-Kawai 레이아웃
  geom_edge_arc(
    aes(width = n, alpha = n),
    arrow = arrow(length = unit(2, 'mm'), type = "closed"),
    strength = 0.3,
    color = "#4ECDC4",
    show.legend = FALSE
  ) +
  geom_node_point(
    size = 8,
    color = "#FF6B6B",
    alpha = 0.8
  ) +
  geom_node_text(
    aes(label = name),
    family = "noto",
    size = 3.5,
    color = "white",
    fontface = "bold"
  ) +
  scale_edge_width_continuous(range = c(0.5, 2.5)) +
  scale_edge_alpha_continuous(range = c(0.3, 0.9)) +
  labs(
    title = "단어 연쇄 패턴 네트워크",
    subtitle = "텍스트 내 단어 순서 관계 시각화",
    caption = "화살표: 단어 진행 방향 | 굵기: 연쇄 빈도"
  ) +
  theme_graph(
    background = "white",
    plot_margin = margin(10, 10, 10, 10)
  ) +
  theme(
    text = element_text(family = "noto"),
    plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
    plot.subtitle = element_text(size = 12, hjust = 0.5),
    plot.caption = element_text(size = 10, color = "#666666")
  )

# 그래프 저장
ggsave("network_bigram.png", p2, width = 12, height = 8, dpi = 300)
cat("✓ 바이그램 네트워크가 'network_bigram.png'로 저장되었습니다.\n")

# ==============================================================================
# 8. 추가 시각화: 단어 빈도 분포
# ==============================================================================

# 8.1 막대 그래프
p3 <- word_freq %>%
  head(20) %>%
  mutate(noun = reorder(noun, n)) %>%
  ggplot(aes(x = noun, y = n, fill = n)) +
  geom_col(show.legend = FALSE) +
  geom_text(aes(label = n), hjust = -0.2, size = 3.5) +
  coord_flip() +
  scale_fill_gradient(low = "#96CEB4", high = "#FF6B6B") +
  labs(
    title = "상위 20개 키워드 빈도",
    subtitle = "텍스트 내 주요 단어 출현 횟수",
    x = "키워드",
    y = "출현 빈도"
  ) +
  theme_minimal() +
  theme(
    text = element_text(family = "noto"),
    plot.title = element_text(size = 16, face = "bold"),
    plot.subtitle = element_text(size = 12, color = "#666666"),
    axis.text.y = element_text(size = 10),
    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank()
  ) +
  expand_limits(y = max(word_freq$n) * 1.1)

ggsave("barplot_word_frequency.png", p3, width = 10, height = 8, dpi = 300)
cat("✓ 단어 빈도 막대 그래프가 'barplot_word_frequency.png'로 저장되었습니다.\n")

# 8.2 단어 빈도 분포 (롱테일)
p4 <- word_freq %>%
  mutate(log_rank = log10(rank), log_freq = log10(n)) %>%
  ggplot(aes(x = log_rank, y = log_freq)) +
  geom_point(color = "#4ECDC4", alpha = 0.6, size = 2) +
  geom_smooth(method = "lm", se = TRUE, color = "#FF6B6B") +
  labs(
    title = "단어 빈도 분포 (지프의 법칙)",
    subtitle = "로그-로그 스케일에서의 순위-빈도 관계",
    x = "log10(순위)",
    y = "log10(빈도)"
  ) +
  theme_minimal() +
  theme(
    text = element_text(family = "noto"),
    plot.title = element_text(size = 16, face = "bold"),
    plot.subtitle = element_text(size = 12, color = "#666666")
  )

ggsave("zipf_distribution.png", p4, width = 10, height = 6, dpi = 300)
cat("✓ 지프 분포 그래프가 'zipf_distribution.png'로 저장되었습니다.\n")

# ==============================================================================
# 9. 분석 결과 저장
# ==============================================================================

# 결과 데이터 저장
write_csv(word_freq, "word_frequency_analysis.csv")
write_csv(bigram_df, "bigram_analysis.csv")

# RData 파일로 전체 환경 저장
save(m_df_clean, word_freq, bigram_df, cooc_matrix_filtered,
     file = "text_mining_results.RData")

cat("\n=== 분석 완료 ===\n")
cat("생성된 파일:\n")
cat("  - wordcloud_enhanced.html (인터랙티브 워드클라우드)\n")
cat("  - network_cooccurrence.png (공출현 네트워크)\n")
cat("  - network_bigram.png (바이그램 네트워크)\n")
cat("  - barplot_word_frequency.png (단어 빈도 막대 그래프)\n")
cat("  - zipf_distribution.png (지프 분포)\n")
cat("  - word_frequency_analysis.csv (단어 빈도 데이터)\n")
cat("  - bigram_analysis.csv (바이그램 데이터)\n")
cat("  - text_mining_results.RData (전체 분석 결과)\n")

# ==============================================================================
# 10. 선택적: 중요도 기반 키워드 추출 (TF-IDF)
# ==============================================================================

# 문서별 TF-IDF 계산 (옵션)
calculate_tfidf <- function(df) {
  # 문서별 단어 빈도 (TF)
  tf <- df %>%
    count(sentence_id, noun) %>%
    group_by(sentence_id) %>%
    mutate(tf = n / sum(n)) %>%
    ungroup()

  # 역문서 빈도 (IDF)
  idf <- tf %>%
    group_by(noun) %>%
    summarise(df = n_distinct(sentence_id)) %>%
    mutate(
      idf = log(n_distinct(tf$sentence_id) / df),
      idf_smooth = log(1 + n_distinct(tf$sentence_id) / df)
    )

  # TF-IDF 계산
  tfidf <- tf %>%
    left_join(idf, by = "noun") %>%
    mutate(tfidf = tf * idf_smooth) %>%
    arrange(desc(tfidf))

  return(tfidf)
}

# TF-IDF 계산 실행
tfidf_results <- calculate_tfidf(m_df_clean)

# 상위 TF-IDF 단어 출력
cat("\n=== 상위 20개 TF-IDF 키워드 (중요도 기준) ===\n")
tfidf_top <- tfidf_results %>%
  group_by(noun) %>%
  summarise(avg_tfidf = mean(tfidf)) %>%
  arrange(desc(avg_tfidf)) %>%
  head(20)
print(tfidf_top)

# ==============================================================================
# 코드 실행 완료 메시지
# ==============================================================================

cat("\n")
cat(strrep("=", 60), "\n")  # 수정: "="*60 → strrep("=", 60)
cat("텍스트 마이닝 분석이 성공적으로 완료되었습니다!\n")
cat("모든 결과 파일이 작업 디렉토리에 저장되었습니다.\n")
cat(strrep("=", 60), "\n")  # 수정: "="*60 → strrep("=", 60)
