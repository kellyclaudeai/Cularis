# Story 3.1: Search Bar Integration Guide

**Quick reference for integrating RestaurantSearchBar into the Home View**

---

## 🚀 Quick Start (5-Minute Integration)

### Step 1: Import the component
The search bar is already available in your project:
```swift
// No import needed - it's in the Cularis module
// File: Cularis/Views/Restaurant/RestaurantSearchBar.swift
```

### Step 2: Add state to your home view
```swift
struct HomeView: View {
    @State private var searchText = ""
    @State private var restaurants: [Restaurant] = []
    
    // Add this computed property
    var filteredRestaurants: [Restaurant] {
        RestaurantSearchBar.filterRestaurants(restaurants, searchText: searchText)
    }
    
    // ... rest of view
}
```

### Step 3: Use filtered restaurants in your List
```swift
var body: some View {
    NavigationStack {
        List(filteredRestaurants) { restaurant in
            // Your existing restaurant row view
            RestaurantRowView(restaurant: restaurant)
        }
        .navigationTitle("Restaurants")
        // Add the searchable modifier
        .searchable(
            text: $searchText,
            prompt: RestaurantSearchBar.defaultPrompt
        )
        // Add empty state for no results
        .overlay {
            if filteredRestaurants.isEmpty && !searchText.isEmpty {
                ContentUnavailableView.search(text: searchText)
            } else if restaurants.isEmpty {
                ContentUnavailableView(
                    "No restaurants yet",
                    systemImage: "fork.knife",
                    description: Text("Tap + to add your first spot")
                )
            }
        }
    }
}
```

That's it! ✅

---

## 📋 Complete Example

```swift
import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Restaurant.dateSaved, order: .reverse) private var restaurants: [Restaurant]
    @State private var searchText = ""
    
    var filteredRestaurants: [Restaurant] {
        RestaurantSearchBar.filterRestaurants(restaurants, searchText: searchText)
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredRestaurants) { restaurant in
                    NavigationLink {
                        RestaurantDetailView(restaurant: restaurant)
                    } label: {
                        RestaurantRowView(restaurant: restaurant)
                    }
                }
                .onDelete(perform: deleteRestaurants)
            }
            .navigationTitle("Restaurants")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        // Show add restaurant sheet
                    } label: {
                        Label("Add Restaurant", systemImage: "plus.circle.fill")
                    }
                }
            }
            .searchable(
                text: $searchText,
                prompt: RestaurantSearchBar.defaultPrompt
            )
            .overlay {
                if filteredRestaurants.isEmpty && !searchText.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else if restaurants.isEmpty {
                    ContentUnavailableView(
                        "No restaurants yet",
                        systemImage: "fork.knife",
                        description: Text("Tap + to add your first spot")
                    )
                }
            }
        }
    }
    
    private func deleteRestaurants(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredRestaurants[index])
        }
    }
}
```

---

## 🔍 What Gets Searched?

The search bar automatically searches across **7 fields**:

1. **Restaurant Name** - e.g., "Chez Panisse"
2. **Cuisine Types** - e.g., "French", "Italian"
3. **Neighborhood** - e.g., "Mission", "Berkeley"
4. **City** - e.g., "San Francisco", "Oakland"
5. **Editorial Notes** - Full-text search in your notes
6. **Tags** - All tags (e.g., "brunch", "date-night")
7. **Source Detail** - Friend names, newsletter names, Instagram handles

**Search is:**
- ✅ Case-insensitive
- ✅ Substring matching (finds "tart" in "Tartine")
- ✅ Real-time (updates as you type)
- ✅ Fast (tested with 1000+ restaurants)

---

## 🎨 Customization Options

### Custom Placeholder Text
```swift
.searchable(
    text: $searchText,
    prompt: "Find your next great meal..."  // Custom prompt
)
```

### Add Search Suggestions (iOS 15+)
```swift
.searchable(
    text: $searchText,
    prompt: RestaurantSearchBar.defaultPrompt
) {
    ForEach(searchSuggestions, id: \.self) { suggestion in
        Text(suggestion).searchCompletion(suggestion)
    }
}
```

### Combine with Filters
```swift
var filteredRestaurants: [Restaurant] {
    let searchFiltered = RestaurantSearchBar.filterRestaurants(
        restaurants, 
        searchText: searchText
    )
    
    // Apply additional filters
    return searchFiltered.filter { restaurant in
        if activeFilters.coverageStatus != nil {
            return restaurant.coverageStatus == activeFilters.coverageStatus
        }
        return true
    }
}
```

---

## 🧪 Testing Your Integration

### Manual Testing Checklist
- [ ] Search bar appears below navigation title
- [ ] Placeholder text reads "Search restaurants, notes, tags"
- [ ] Clear button (X) appears when typing
- [ ] Results update in real-time as you type
- [ ] Search is case-insensitive
- [ ] Empty state shows when no results
- [ ] Tapping a result navigates to detail view
- [ ] Search text persists when navigating back

### Test Cases to Try
1. **Search by name:** Type "tart" → should find "Tartine"
2. **Search by cuisine:** Type "italian" → finds all Italian restaurants
3. **Search by location:** Type "mission" → finds Mission restaurants
4. **Search by notes:** Type a word from your notes
5. **Search by tag:** Type "brunch" → finds tagged restaurants
6. **No results:** Type "zzzzz" → shows empty state
7. **Clear search:** Tap X button → shows all restaurants

---

## 🐛 Troubleshooting

### Search bar not appearing
**Problem:** `.searchable()` modifier not visible  
**Solution:** Make sure you're using `NavigationStack` (not `NavigationView`)

```swift
// ✅ Correct
NavigationStack {
    List { ... }
    .searchable(...)
}

// ❌ Wrong (deprecated)
NavigationView {
    List { ... }
    .searchable(...)
}
```

### Results not filtering
**Problem:** Using `restaurants` instead of `filteredRestaurants`  
**Solution:** Make sure to use the computed property:

```swift
// ❌ Wrong
List(restaurants) { ... }

// ✅ Correct
List(filteredRestaurants) { ... }
```

### Empty state not showing
**Problem:** Overlay conditions not correct  
**Solution:** Check both conditions:

```swift
.overlay {
    if filteredRestaurants.isEmpty && !searchText.isEmpty {
        // No search results
        ContentUnavailableView.search(text: searchText)
    } else if restaurants.isEmpty {
        // No restaurants at all
        ContentUnavailableView(...)
    }
}
```

---

## 🚀 Performance Tips

### For Large Lists (500+ restaurants)
The search is already optimized, but you can add debouncing if needed:

```swift
@State private var searchText = ""
@State private var debouncedSearchText = ""

var body: some View {
    List(filteredRestaurants) { ... }
        .searchable(text: $searchText, prompt: RestaurantSearchBar.defaultPrompt)
        .onChange(of: searchText) { oldValue, newValue in
            // Debounce: wait 300ms after user stops typing
            Task {
                try? await Task.sleep(nanoseconds: 300_000_000)
                if searchText == newValue {
                    debouncedSearchText = newValue
                }
            }
        }
}

var filteredRestaurants: [Restaurant] {
    RestaurantSearchBar.filterRestaurants(restaurants, searchText: debouncedSearchText)
}
```

### For Very Large Lists (1000+ restaurants)
Consider pagination or virtualization (but test first - search is already fast!):

```swift
var filteredRestaurants: [Restaurant] {
    let filtered = RestaurantSearchBar.filterRestaurants(restaurants, searchText: searchText)
    return Array(filtered.prefix(100))  // Show first 100 results
}
```

---

## 📚 API Reference

### `RestaurantSearchBar.defaultPrompt`
```swift
static let defaultPrompt: String
```
The default placeholder text: "Search restaurants, notes, tags"

### `RestaurantSearchBar.filterRestaurants(_:searchText:)`
```swift
static func filterRestaurants(
    _ restaurants: [Restaurant],
    searchText: String
) -> [Restaurant]
```

**Parameters:**
- `restaurants`: Array of restaurants to filter
- `searchText`: Current search query

**Returns:**
- Filtered array of restaurants matching the search query
- Returns all restaurants if `searchText` is empty

**Search Fields:**
- Restaurant name
- Cuisine types (array)
- Neighborhood (optional)
- City
- Editorial notes (optional)
- Tags (array)
- Source detail (optional)

---

## 🎯 Next Steps

After integrating the search bar:

1. **Story 3.2:** Add filter button to toolbar
2. **Story 3.3:** Add sort options
3. **Story 3.4:** Implement filter sheet
4. **Story 3.5:** Add restaurant row view
5. **Story 3.6:** Connect to SwiftData

---

## 💡 Tips & Best Practices

### DO ✅
- Use `filteredRestaurants` computed property (keeps code clean)
- Use `RestaurantSearchBar.defaultPrompt` (consistent UX)
- Show empty state when no results
- Let SwiftUI handle keyboard dismissal

### DON'T ❌
- Don't add artificial delays (search is already fast)
- Don't filter in the List directly (use computed property)
- Don't forget the empty state overlay
- Don't customize the search bar appearance (respect iOS HIG)

---

## 📞 Support

**Questions or Issues?**
- Check the unit tests: `CularisTests/RestaurantSearchBarTests.swift`
- Review the example: `RestaurantSearchBar.swift` (preview section)
- See completion report: `_bmad-output/story-3.1-completion-report.md`

**Found a Bug?**
- File an issue with steps to reproduce
- Include search text and expected vs actual results
- Mention iOS version and device

---

**Last Updated:** 2026-02-28  
**Component Version:** 1.0.0  
**Compatible with:** iOS 18.0+, SwiftUI 5.0+
