# 텍스트 네트워크 분석 스크립트
# Text Network Analysis Script

# 필수 패키지 로드 / Load required packages
library(stringr)
library(dplyr)
library(tidytext)
library(tidyr)
library(igraph)
library(ggraph)
library(ggplot2)

# 1. 텍스트 파일 읽기 / Read text file
data_file <- "../data/speech_moon.txt"

if (!file.exists(data_file)) {
  stop("데이터 파일이 없습니다. data/ 폴더에 speech_moon.txt 파일을 넣어주세요.")
}

raw_text <- readLines(data_file, encoding = "UTF-8")
cat("총", length(raw_text), "줄의 텍스트를 읽었습니다.\n\n")

# 2. 텍스트 전처리 / Text preprocessing
text_clean <- raw_text %>%
  str_replace_all("[^가-힣 ]", " ") %>%  # 한글과 공백만 유지
  str_squish() %>%                        # 중복 공백 제거
  str_trim()                              # 앞뒤 공백 제거

# 빈 줄 제거
text_clean <- text_clean[text_clean != ""]

# 데이터프레임 변환
text_df <- tibble(
  line = 1:length(text_clean),
  text = text_clean
)

head(text_df)

# 3. 단어 토큰화 / Word tokenization
word_tokens <- text_df %>%
  unnest_tokens(input = text,
                output = word,
                token = "words")

# 한 글자 단어 제거
word_tokens <- word_tokens %>%
  filter(str_count(word) > 1)

# 4. 동시 출현 분석 / Co-occurrence analysis
# 같은 줄에 출현하는 단어 쌍 찾기
word_pairs <- word_tokens %>%
  inner_join(word_tokens, by = "line", relationship = "many-to-many") %>%
  filter(word.x < word.y) %>%  # 중복 제거 (A-B와 B-A는 같음)
  count(word.x, word.y, sort = TRUE)

# 상위 동시 출현 단어 쌍
cat("\n상위 동시 출현 단어 쌍:\n")
print(head(word_pairs, 20))

# 5. 네트워크 그래프 생성 / Create network graph
# 빈도가 높은 상위 관계만 선택 (예: 상위 50개)
top_pairs <- word_pairs %>%
  head(50)

# igraph 객체 생성
graph <- graph_from_data_frame(
  d = top_pairs,
  directed = FALSE
)

# 엣지 가중치 설정
E(graph)$weight <- top_pairs$n

# 6. 네트워크 시각화 / Network visualization
# 기본 네트워크 그래프
set.seed(1234)
p1 <- ggraph(graph, layout = "fr") +  # Fruchterman-Reingold layout
  geom_edge_link(aes(edge_alpha = weight, edge_width = weight),
                 edge_colour = "gray50") +
  scale_edge_width(range = c(1.5, 8)) +
  scale_edge_alpha(range = c(0.5, 1.0)) +
  geom_node_point(color = "#4472C4", size = 14, alpha = 0.9) +
  geom_node_text(aes(label = name),
                 repel = TRUE,
                 size = 7,
                 fontface = "bold",
                 bg.color = "white",
                 bg.r = 0.15,
                 force = 2,
                 max.overlaps = Inf,
                 family = "sans") +
  theme_graph() +
  labs(title = "단어 네트워크 분석",
       subtitle = "동시 출현 기반 단어 관계")

ggsave("../output/plots/network_basic.png", p1,
       width = 14, height = 12, dpi = 300)
print(p1)

# 7. 중심성 분석 / Centrality analysis
# Degree centrality (연결 정도)
degree_cent <- degree(graph)
degree_df <- tibble(
  word = names(degree_cent),
  degree = degree_cent
) %>%
  arrange(desc(degree))

cat("\n연결 정도 중심성 상위 단어:\n")
print(head(degree_df, 10))

# Betweenness centrality (매개 중심성)
between_cent <- betweenness(graph)
between_df <- tibble(
  word = names(between_cent),
  betweenness = between_cent
) %>%
  arrange(desc(betweenness))

cat("\n매개 중심성 상위 단어:\n")
print(head(between_df, 10))

# Closeness centrality (근접 중심성)
close_cent <- closeness(graph)
close_df <- tibble(
  word = names(close_cent),
  closeness = close_cent
) %>%
  arrange(desc(closeness))

cat("\n근접 중심성 상위 단어:\n")
print(head(close_df, 10))

# 8. 중심성을 반영한 네트워크 시각화 / Network with centrality
# 노드 크기를 degree centrality로 조정
V(graph)$size <- degree_cent

set.seed(1234)
p2 <- ggraph(graph, layout = "fr") +
  geom_edge_link(aes(edge_alpha = weight, edge_width = weight),
                 edge_colour = "gray50") +
  scale_edge_width(range = c(1.5, 8)) +
  scale_edge_alpha(range = c(0.5, 1.0)) +
  geom_node_point(aes(size = size), color = "#E74C3C", alpha = 0.9) +
  geom_node_text(aes(label = name),
                 repel = TRUE,
                 size = 7,
                 fontface = "bold",
                 bg.color = "white",
                 bg.r = 0.15,
                 force = 2,
                 max.overlaps = Inf,
                 family = "sans") +
  scale_size_continuous(range = c(8, 25)) +
  theme_graph() +
  theme(legend.position = "none") +
  labs(title = "단어 네트워크 분석 (연결 정도 중심성 반영)",
       subtitle = "노드 크기 = 연결 정도")

ggsave("../output/plots/network_centrality.png", p2,
       width = 14, height = 12, dpi = 300)
print(p2)

# 9. 커뮤니티 탐지 / Community detection
# Louvain 알고리즘으로 커뮤니티 탐지
communities <- cluster_louvain(graph)
V(graph)$community <- membership(communities)

cat("\n탐지된 커뮤니티 수:", max(V(graph)$community), "\n")

# 커뮤니티별 네트워크 시각화
set.seed(1234)
p3 <- ggraph(graph, layout = "fr") +
  geom_edge_link(aes(edge_alpha = weight, edge_width = weight),
                 edge_colour = "gray50") +
  scale_edge_width(range = c(1.5, 8)) +
  scale_edge_alpha(range = c(0.5, 1.0)) +
  geom_node_point(aes(color = factor(community), size = size),
                  alpha = 0.9) +
  geom_node_text(aes(label = name),
                 repel = TRUE,
                 size = 7,
                 fontface = "bold",
                 bg.color = "white",
                 bg.r = 0.15,
                 force = 2,
                 max.overlaps = Inf,
                 family = "sans") +
  scale_size_continuous(range = c(8, 25)) +
  scale_color_brewer(palette = "Set2") +
  theme_graph() +
  theme(legend.position = "bottom") +
  labs(title = "단어 네트워크 커뮤니티 분석",
       subtitle = "색상 = 커뮤니티",
       color = "커뮤니티")

ggsave("../output/plots/network_community.png", p3,
       width = 14, height = 12, dpi = 300)
print(p3)

# 10. 결과 저장 / Save results
write.csv(word_pairs, "../output/word_pairs.csv",
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(degree_df, "../output/centrality_degree.csv",
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(between_df, "../output/centrality_betweenness.csv",
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(close_df, "../output/centrality_closeness.csv",
          row.names = FALSE, fileEncoding = "UTF-8")

# 커뮤니티 정보 저장
community_df <- tibble(
  word = V(graph)$name,
  community = V(graph)$community,
  degree = degree_cent[V(graph)$name]
) %>%
  arrange(community, desc(degree))

write.csv(community_df, "../output/network_communities.csv",
          row.names = FALSE, fileEncoding = "UTF-8")

cat("\n네트워크 분석 완료! 결과는 output/ 폴더에 저장되었습니다.\n")
cat("- 네트워크 그래프: output/plots/network_*.png\n")
cat("- 동시 출현 데이터: output/word_pairs.csv\n")
cat("- 중심성 지표: output/centrality_*.csv\n")
cat("- 커뮤니티 정보: output/network_communities.csv\n")

# ==============================================================================
# 11. 공출현 네트워크 & 바이그램 네트워크 (고급 시각화)
# 아래 섹션은 KoNLP 형태소 분석 기반 m_df_clean, word_freq, bigram_df가
# 사전에 준비되어 있을 때 사용합니다.
# ==============================================================================

# 11.1 공출현 네트워크 구축
# ------------------------------------------------------------------------------

# 문장별 단어 그룹화
# sentence_words <- m_df_clean %>%
#   group_by(sentence_id) %>%
#   summarise(words = list(unique(noun))) %>%
#   ungroup()

# 공출현 매트릭스 생성 함수
create_cooccurrence_matrix <- function(sentence_words) {
  all_words <- unique(unlist(sentence_words$words))
  n_words <- length(all_words)

  cooc_matrix <- matrix(0, nrow = n_words, ncol = n_words,
                        dimnames = list(all_words, all_words))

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

# --- 이하 코드는 sentence_words, word_freq, bigram_df 준비 후 실행 ---

# cooc_matrix <- create_cooccurrence_matrix(sentence_words)
#
# top_words <- word_freq %>%
#   head(30) %>%
#   pull(noun)
#
# cooc_matrix_filtered <- cooc_matrix[top_words, top_words]
# diag(cooc_matrix_filtered) <- 0

# 11.2 공출현 네트워크 그래프 생성
# ------------------------------------------------------------------------------

# g <- graph_from_adjacency_matrix(
#   cooc_matrix_filtered,
#   mode = "undirected",
#   weighted = TRUE,
#   diag = FALSE
# )
#
# V(g)$frequency <- word_freq %>%
#   filter(noun %in% V(g)$name) %>%
#   arrange(match(noun, V(g)$name)) %>%
#   pull(n)
#
# V(g)$rank <- word_freq %>%
#   filter(noun %in% V(g)$name) %>%
#   arrange(match(noun, V(g)$name)) %>%
#   pull(rank)
#
# E(g)$weight_normalized <- E(g)$weight / max(E(g)$weight)
# g <- delete_edges(g, E(g)[weight_normalized < 0.1])

# 11.3 공출현 네트워크 시각화 (강화판)
# ------------------------------------------------------------------------------

# tg <- as_tbl_graph(g)
# set.seed(123)
#
# p_cooc <- ggraph(tg, layout = 'fr') +
#   geom_edge_link(
#     aes(width = weight, alpha = weight),
#     color = "#777777",
#     show.legend = FALSE
#   ) +
#   geom_node_point(
#     aes(size = frequency, color = rank),
#     alpha = 0.9
#   ) +
#   geom_node_text(
#     aes(label = name),
#     repel = TRUE,
#     family = "noto",
#     size = 12,              # 2배 확대 (기존 6)
#     color = "black",
#     fontface = "bold",
#     bg.color = "white",
#     bg.r = 0.15,
#     force = 2,
#     max.overlaps = Inf
#   ) +
#   scale_edge_width_continuous(range = c(1.5, 8)) +   # 강화 (기존 0.5~3)
#   scale_edge_alpha_continuous(range = c(0.5, 1.0)) + # 강화 (기존 0.3~0.8)
#   scale_size_continuous(range = c(10, 40), name = "출현 빈도") + # 2배 확대 (기존 5~20)
#   scale_color_gradient(low = "#FF6B6B", high = "#4ECDC4", name = "순위") +
#   labs(
#     title = "키워드 공출현 네트워크",
#     subtitle = "단어 간 연결 강도와 중요도 시각화",
#     caption = "노드 크기: 출현 빈도 | 엣지 굵기: 공출현 빈도"
#   ) +
#   theme_graph(
#     background = "white",
#     plot_margin = margin(15, 15, 15, 15)
#   ) +
#   theme(
#     text = element_text(family = "noto"),
#     plot.title = element_text(size = 20, face = "bold", hjust = 0.5),
#     plot.subtitle = element_text(size = 14, hjust = 0.5),
#     plot.caption = element_text(size = 12, color = "#666666"),
#     legend.title = element_text(size = 12, face = "bold"),
#     legend.text = element_text(size = 11),
#     legend.position = "right"
#   )
#
# ggsave("network_cooccurrence.png", p_cooc, width = 16, height = 10, dpi = 300)
# cat("✓ 공출현 네트워크가 'network_cooccurrence.png'로 저장되었습니다.\n")

# 11.4 바이그램 네트워크 시각화 (강화판)
# ------------------------------------------------------------------------------

# bigram_graph <- bigram_df %>%
#   head(30) %>%
#   select(noun, next_noun, n) %>%
#   graph_from_data_frame(directed = TRUE)
#
# tg_bigram <- as_tbl_graph(bigram_graph)
#
# p_bigram <- ggraph(tg_bigram, layout = 'kk') +
#   geom_edge_arc(
#     aes(width = n, alpha = n),
#     arrow = arrow(length = unit(5, 'mm'), type = "closed"), # 강화 (기존 3mm)
#     strength = 0.3,
#     color = "#4ECDC4",
#     show.legend = FALSE
#   ) +
#   geom_node_point(
#     size = 22,              # 2배 확대 (기존 12)
#     color = "#FF6B6B",
#     alpha = 0.9
#   ) +
#   geom_node_text(
#     aes(label = name),
#     family = "noto",
#     size = 10,              # 2배 확대 (기존 5)
#     color = "white",
#     fontface = "bold"
#   ) +
#   scale_edge_width_continuous(range = c(2, 10)) +    # 강화 (기존 1~4)
#   scale_edge_alpha_continuous(range = c(0.6, 1.0)) + # 강화 (기존 0.4~0.9)
#   labs(
#     title = "단어 연쇄 패턴 네트워크",
#     subtitle = "텍스트 내 단어 순서 관계 시각화",
#     caption = "화살표: 단어 진행 방향 | 굵기: 연쇄 빈도"
#   ) +
#   theme_graph(
#     background = "white",
#     plot_margin = margin(15, 15, 15, 15)
#   ) +
#   theme(
#     text = element_text(family = "noto"),
#     plot.title = element_text(size = 20, face = "bold", hjust = 0.5),
#     plot.subtitle = element_text(size = 14, hjust = 0.5),
#     plot.caption = element_text(size = 12, color = "#666666")
#   )
#
# ggsave("network_bigram.png", p_bigram, width = 16, height = 10, dpi = 300)
# cat("✓ 바이그램 네트워크가 'network_bigram.png'로 저장되었습니다.\n")
