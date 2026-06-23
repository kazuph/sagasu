import Foundation
import Testing
@testable import Sagasu

@Test
func linearSearchDecodesIssueSearchResults() throws {
    let data = """
    {
      "data": {
        "searchIssues": {
          "nodes": [
            {
              "identifier": "EXA-123",
              "title": "Fix launcher search",
              "url": "https://linear.app/example/issue/EXA-123/fix-launcher-search",
              "team": {
                "key": "EXA",
                "name": "Example"
              },
              "state": {
                "name": "In Progress"
              },
              "assignee": {
                "name": "Sample User"
              }
            }
          ]
        }
      }
    }
    """.data(using: .utf8)!

    let results = try LinearSearchService.searchResults(from: data)

    #expect(results.count == 1)
    #expect(results[0].title == "EXA-123 Fix launcher search")
    #expect(results[0].subtitle == "EXA · In Progress · Sample User")
    #expect(results[0].detail == "https://linear.app/example/issue/EXA-123/fix-launcher-search")
}

@Test
func linearSearchSurfacesGraphQLErrors() throws {
    let data = """
    {
      "errors": [
        {
          "message": "Authentication required"
        }
      ]
    }
    """.data(using: .utf8)!

    #expect(throws: LauncherError.self) {
        _ = try LinearSearchService.searchResults(from: data)
    }
}

@Test
func linearSearchExtractsGraphQLErrorMessageFromHTTPFailureBody() {
    let data = """
    {
      "errors": [
        {
          "message": "Variable \\"$query\\" of type \\"String\\" used in position expecting type \\"String!\\"."
        }
      ]
    }
    """.data(using: .utf8)!

    #expect(LinearSearchService.graphQLErrorMessage(from: data) == "Variable \"$query\" of type \"String\" used in position expecting type \"String!\".")
}
