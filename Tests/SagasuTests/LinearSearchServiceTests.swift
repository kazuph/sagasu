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
                "name": "In Progress",
                "type": "started"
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
func linearSearchFiltersDoneAndSortsByWorkflowPriority() throws {
    let data = """
    {
      "data": {
        "searchIssues": {
          "nodes": [
            {
              "identifier": "EXA-1",
              "title": "Backlog item",
              "url": "https://linear.app/example/issue/EXA-1/backlog-item",
              "team": { "key": "EXA", "name": "Example" },
              "state": { "name": "Backlog", "type": "backlog" },
              "assignee": null
            },
            {
              "identifier": "EXA-2",
              "title": "Done item",
              "url": "https://linear.app/example/issue/EXA-2/done-item",
              "team": { "key": "EXA", "name": "Example" },
              "state": { "name": "Done", "type": "completed" },
              "assignee": null
            },
            {
              "identifier": "EXA-3",
              "title": "Todo item",
              "url": "https://linear.app/example/issue/EXA-3/todo-item",
              "team": { "key": "EXA", "name": "Example" },
              "state": { "name": "Todo", "type": "unstarted" },
              "assignee": null
            },
            {
              "identifier": "EXA-4",
              "title": "In Progress item",
              "url": "https://linear.app/example/issue/EXA-4/in-progress-item",
              "team": { "key": "EXA", "name": "Example" },
              "state": { "name": "In Progress", "type": "started" },
              "assignee": null
            },
            {
              "identifier": "EXA-5",
              "title": "Human Review item",
              "url": "https://linear.app/example/issue/EXA-5/human-review-item",
              "team": { "key": "EXA", "name": "Example" },
              "state": { "name": "Human Review", "type": "started" },
              "assignee": null
            }
          ]
        }
      }
    }
    """.data(using: .utf8)!

    let results = try LinearSearchService.searchResults(from: data)

    #expect(results.map(\.title) == [
        "EXA-5 Human Review item",
        "EXA-4 In Progress item",
        "EXA-3 Todo item",
        "EXA-1 Backlog item"
    ])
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
