/// Category inference logic for Philippine receipts
String inferCategory(String text, String vendor) {
  final lower = text.toLowerCase();
  final v = vendor.toLowerCase();
  
  if (lower.contains('jollibee') || lower.contains('mcdonald') || 
      lower.contains('kfc') || lower.contains('mang inasal') || 
      lower.contains('restaurant') || v.contains('jollibee') || 
      v.contains('mcdonald') || v.contains('mang inasal')) {
    return 'Dining';
  }
  
  if (lower.contains('sm supermarket') || lower.contains('puregold') || 
      lower.contains('robinsons') || lower.contains('savemore') || 
      lower.contains('grocery') || lower.contains('sari-sari')) {
    return 'Groceries';
  }
  
  if (lower.contains('shell') || lower.contains('petron') || 
      lower.contains('caltex') || lower.contains('grab') || 
      lower.contains('transport') || lower.contains('taxi') || 
      lower.contains('tricycle') || lower.contains('jeep')) {
    return 'Transportation';
  }
  
  if (lower.contains('meralco') || lower.contains('manila water') || 
      lower.contains('pldt') || lower.contains('globe') || 
      lower.contains('smart') || lower.contains('utilities') || 
      lower.contains('electric') || lower.contains('water')) {
    return 'Utilities';
  }
  
  return 'Other';
}

