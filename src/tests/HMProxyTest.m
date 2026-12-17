// Hive Cameo Framework
// Copyright (C) 2008-2022 Hive Solutions Lda.
//
// This file is part of Hive Cameo Framework.
//
// Hive Cameo Framework is free software: you can redistribute it and/or modify
// it under the terms of the Apache License as published by the Apache
// Foundation, either version 2.0 of the License, or (at your option) any
// later version.
//
// Hive Cameo Framework is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// Apache License for more details.
//
// You should have received a copy of the Apache License along with
// Hive Cameo Framework. If not, see <http://www.apache.org/licenses/>.

// __author__    = João Magalhães <joamag@hive.pt>
// __copyright__ = Copyright (c) 2008-2022 Hive Solutions Lda.
// __license__   = Apache License, Version 2.0

#import "HMProxyTest.h"

@implementation HMProxyTest

- (void)testGet {
    XCTestExpectation *firstExpectation = [self expectationWithDescription:@"first"];
    [HMProxy.singleton get:@"http://httpbin.org/ip"
                  callback:^(NSDictionary *result, NSError *error) {
                      XCTAssertEqual(result.count, 1, "size must be one");
                      XCTAssertNil(error);
                      [firstExpectation fulfill];
                  }];

    XCTestExpectation *secondExpectation = [self expectationWithDescription:@"second"];
    NSDictionary *parameters = @{@"first" : @1};
    [HMProxy.singleton get:@"http://httpbin.org/ip"
                parameters:parameters
                  callback:^(NSDictionary *result, NSError *error) {
                      XCTAssertEqual(result.count, 1, "size must be one");
                      XCTAssertNil(error);
                      [secondExpectation fulfill];
                  }];

    // the timeout is far past the time of the requests, so that a machine that
    // stalls (eg: for a minute in CI) never fails them, as the wait ends once
    // both are answered
    [self waitForExpectationsWithTimeout:120 handler:^(NSError *error) {}];
}

- (void)testCleanup {
    // a request of the proxy cancelled while it loads is released by it (as
    // it's never answered), with its callback that is never called
    __block bool called = NO;
    HMProxyRequest *request = [HMProxy.singleton get:@"http://127.0.0.1:9/ip"
                                            callback:^(NSDictionary *result, NSError *error) {
                                                called = YES;
                                            }];
    id delegate = request.delegate;
    XCTAssertTrue([HMProxy.singleton.requests containsObject:request], "request must be kept while it loads");
    XCTAssertTrue([HMProxy.singleton.delegates containsObject:delegate], "delegate must be kept while it loads");
    [request cancel];
    XCTAssertFalse([HMProxy.singleton.requests containsObject:request], "cancelled request must be released");
    XCTAssertFalse([HMProxy.singleton.delegates containsObject:delegate], "delegate of the cancelled request must be released");
    [[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.1]];
    XCTAssertFalse(called, "callback of the cancelled request must never be called");
}

@end
