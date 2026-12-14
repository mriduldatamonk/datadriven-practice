def most_frequent_review(store_reviews: dict[str, list[str]]) -> str:

  count = {}

  for store, reviews in store_reviews.items():
    for review in set(reviews):
      count[review] = count.get(review, 0) + 1

  return min(count, key=lambda x: (-count[x], x))
