# 영문 텍스트 마이닝 스크립트
# English Text Mining Script

# 필수 패키지 로드 / Load required packages
library(stringr)
library(dplyr)
library(tidytext)
library(ggplot2)
library(ggwordcloud)
library(tm)  # Text Mining package

# 1. 텍스트 파일 읽기 / Read text file
data_file <- "../data/english_text.txt"

if (!file.exists(data_file)) {
  stop("Data file not found. Please add english_text.txt to the data/ folder.")
}

raw_text <- readLines(data_file, encoding = "UTF-8")
head(raw_text)

# 2. 텍스트 전처리 / Text preprocessing
# Remove special characters, keep only letters and spaces
text_clean <- raw_text %>%
  str_replace_all("[^A-Za-z ]", " ") %>%  # Keep only letters and spaces
  str_to_lower() %>%                      # Convert to lowercase
  str_squish()                            # Remove extra whitespace

head(text_clean)

# 3. 데이터프레임 변환 / Convert to tibble
text_df <- tibble(text = text_clean)
head(text_df)

# 4. 토큰화 / Tokenization
# Tokenize by words
word_tokens <- text_df %>%
  unnest_tokens(input = text,
                output = word,
                token = "words")

# 5. 불용어 제거 / Remove stop words
# Load English stop words
data("stop_words")

word_tokens_filtered <- word_tokens %>%
  anti_join(stop_words, by = "word")

# 6. 단어 빈도 분석 / Word frequency analysis
word_freq <- word_tokens_filtered %>%
  count(word, sort = TRUE)

# Filter out very short words (1-2 characters)
word_freq <- word_freq %>%
  filter(str_length(word) > 2)

print(word_freq)

# 7. 상위 20개 단어 추출 / Extract top 20 words
top20 <- word_freq %>% head(20)
print(top20)

# 8. 막대 그래프 생성 / Create bar chart
p1 <- ggplot(top20, aes(x = reorder(word, n), y = n)) +
  geom_col(fill = "#2E7D32") +
  coord_flip() +
  geom_text(aes(label = n), hjust = -0.3) +
  labs(title = "Top 20 Most Frequent Words",
       subtitle = "English Text Mining Analysis",
       x = NULL,
       y = "Frequency") +
  theme_minimal() +
  theme(title = element_text(size = 13),
        plot.title = element_text(face = "bold"))

# Save plot
ggsave("../output/plots/top20_english_barplot.png", p1, width = 10, height = 8, dpi = 300)
print(p1)

# 9. 워드클라우드 생성 / Create word cloud
# Basic word cloud
p2 <- ggplot(word_freq, aes(label = word, size = n)) +
  geom_text_wordcloud(seed = 1234) +
  scale_radius(limits = c(3, NA),
               range = c(3, 30)) +
  theme_minimal()

ggsave("../output/wordclouds/wordcloud_english_basic.png", p2, width = 12, height = 10, dpi = 300)
print(p2)

# Color word cloud
p3 <- ggplot(word_freq,
             aes(label = word,
                 size = n,
                 col = n)) +
  geom_text_wordcloud(seed = 1234) +
  scale_radius(limits = c(3, NA),
               range = c(3, 30)) +
  scale_color_gradient(low = "#81C784",
                       high = "#1B5E20") +
  theme_minimal()

ggsave("../output/wordclouds/wordcloud_english_color.png", p3, width = 12, height = 10, dpi = 300)
print(p3)

# 10. TF-IDF 분석 (선택사항) / TF-IDF Analysis (Optional)
# Create document IDs
text_df_with_id <- text_df %>%
  mutate(document = row_number())

# Tokenize with document IDs
word_tokens_with_doc <- text_df_with_id %>%
  unnest_tokens(input = text,
                output = word,
                token = "words") %>%
  anti_join(stop_words, by = "word") %>%
  filter(str_length(word) > 2)

# Calculate TF-IDF
word_tfidf <- word_tokens_with_doc %>%
  count(document, word) %>%
  bind_tf_idf(word, document, n) %>%
  arrange(desc(tf_idf))

# Top words by TF-IDF
top_tfidf <- word_tfidf %>%
  group_by(word) %>%
  summarize(mean_tfidf = mean(tf_idf)) %>%
  arrange(desc(mean_tfidf)) %>%
  head(20)

print("Top 20 words by TF-IDF:")
print(top_tfidf)

# 11. 결과 저장 / Save results
write.csv(word_freq, "../output/word_frequency_english.csv", row.names = FALSE)
write.csv(top20, "../output/top20_words_english.csv", row.names = FALSE)
write.csv(top_tfidf, "../output/tfidf_scores_english.csv", row.names = FALSE)

cat("\nAnalysis completed! Results saved in output/ folder.\n")
cat("- Bar chart: output/plots/top20_english_barplot.png\n")
cat("- Word clouds: output/wordclouds/wordcloud_english_*.png\n")
cat("- Frequency data: output/word_frequency_english.csv, top20_words_english.csv\n")
cat("- TF-IDF scores: output/tfidf_scores_english.csv\n")
