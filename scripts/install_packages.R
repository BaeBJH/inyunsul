# R 패키지 설치 스크립트
# R Package Installation Script

cat("텍스트 마이닝에 필요한 R 패키지를 설치합니다.\n")
cat("Installing R packages required for text mining...\n\n")

# 필수 패키지 목록 / Required packages
packages <- c(
  "stringr",       # 문자열 처리 / String manipulation
  "dplyr",         # 데이터 조작 / Data manipulation
  "tidytext",      # 텍스트 마이닝 / Text mining
  "tidyr",         # 데이터 정리 / Data tidying
  "ggplot2",       # 시각화 / Visualization
  "ggwordcloud",   # 워드클라우드 / Word cloud
  "tm",            # 텍스트 마이닝 / Text mining
  "igraph",        # 네트워크 분석 / Network analysis
  "ggraph",        # 네트워크 시각화 / Network visualization
  "widyr"          # 단어 쌍 분석 / Pairwise analysis
)

# 설치되지 않은 패키지 확인 / Check for uninstalled packages
new_packages <- packages[!(packages %in% installed.packages()[,"Package"])]

# 패키지 설치 / Install packages
if(length(new_packages) > 0) {
  cat("다음 패키지를 설치합니다 / Installing the following packages:\n")
  print(new_packages)
  cat("\n")

  install.packages(new_packages, dependencies = TRUE)

  cat("\n설치 완료! / Installation completed!\n")
} else {
  cat("모든 필수 패키지가 이미 설치되어 있습니다.\n")
  cat("All required packages are already installed.\n")
}

# 설치된 패키지 버전 확인 / Check installed package versions
cat("\n설치된 패키지 버전 / Installed package versions:\n")
cat("=" %s+% rep("=", 50) %s+% "\n")

for(pkg in packages) {
  if(pkg %in% installed.packages()[,"Package"]) {
    version <- packageVersion(pkg)
    cat(sprintf("%-20s: %s\n", pkg, version))
  } else {
    cat(sprintf("%-20s: NOT INSTALLED\n", pkg))
  }
}

cat("\n패키지 로드 테스트 / Testing package loading:\n")
cat("=" %s+% rep("=", 50) %s+% "\n")

# 패키지 로드 테스트 / Test loading packages
for(pkg in packages) {
  result <- tryCatch({
    library(pkg, character.only = TRUE)
    "OK"
  }, error = function(e) {
    paste("ERROR:", e$message)
  })
  cat(sprintf("%-20s: %s\n", pkg, result))
}

cat("\n설치 및 테스트가 완료되었습니다!\n")
cat("Installation and testing completed!\n")
