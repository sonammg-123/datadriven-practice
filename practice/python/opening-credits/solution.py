def unique_letters(text):
  
  seen = set()
  result = []
  
  for ch in text:
    if ch.isalpha():
      low = ch.lower()
      if low not in seen:
        seen.add(low)
        result.append(low)
  return "".join(result)
