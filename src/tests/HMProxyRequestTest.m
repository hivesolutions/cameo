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

#import "HMProxyRequestTest.h"

#import "HMMocks.h"

@implementation HMProxyRequestTest

- (void)testInitWithPath {
    UIViewController *controller = [[UIViewController alloc] init];
    HMProxyRequest *request = [[HMProxyRequest alloc] initWithPath:controller path:@"stores.json"];
    XCTAssertEqual(request.controller, controller, "controller must be kept");
    XCTAssertTrue(request.useSession, "session must be used by default");
    XCTAssertTrue(request.useMask, "mask must be used by default");
    XCTAssertTrue(request.useAlert, "alert must be used by default");

    request = [[HMProxyRequest alloc] initWithPath:controller path:@"stores.json" loginPath:@"session.json"];
    XCTAssertTrue(request.useMask, "mask must be used by default with a login path");
    XCTAssertTrue(request.useAlert, "alert must be used by default with a login path");
    XCTAssertTrue([[HMProxyRequest alloc] init].useMask, "mask must be used by default with no path");
    XCTAssertTrue([[HMProxyRequest alloc] init].useAlert, "alert must be used by default with no path");
}

- (void)testCancel {
    // a request that fails (nothing listens at the address) tells its error
    // (at once, waited for by the delegate), so that the cancelled one below
    // is known to tell nothing for the same, the timeout far past it so that a
    // machine that stalls (eg: for a minute in CI) never fails it, as the wait
    // ends once the error is told
    UIViewController *controller = [[UIViewController alloc] init];
    HMProxyRequestDelegateMock *delegate = [[HMProxyRequestDelegateMock alloc] init];
    delegate.expectation = [self expectationWithDescription:@"told"];
    HMProxyRequest *request = [[HMProxyRequest alloc] initWithPath:controller path:@"stores.json"];
    request.baseUrl = @"http://127.0.0.1:9/";
    request.sessionId = @"session";
    request.useMask = NO;
    request.delegate = delegate;
    [request load];
    [self waitForExpectationsWithTimeout:120.0 handler:nil];
    XCTAssertEqualObjects(delegate.calls, @[@"error"], "failed request must tell its error");

    // the request cancelled while it loads (eg: the application leaving the
    // screen) tells only its cancel, neither data nor an error, its
    // connection released, its mask hidden and its loading over
    delegate = [[HMProxyRequestDelegateMock alloc] init];
    request = [[HMProxyRequest alloc] initWithPath:controller path:@"stores.json"];
    request.baseUrl = @"http://127.0.0.1:9/";
    request.sessionId = @"session";
    request.delegate = delegate;
    [request load];
    XCTAssertTrue(request.loading, "request must be in loading");
    XCTAssertNotNil(request.request.connection, "request must have a connection in loading");
    [request cancel];
    XCTAssertFalse(request.loading, "cancelled request must not be in loading");
    XCTAssertNil(request.request.connection, "connection of the cancelled request must be released");
    XCTAssertEqual(request.mask.alpha, 0.0, "mask must be faded out once cancelled");
    [[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.1]];
    XCTAssertEqualObjects(delegate.calls, @[@"cancel"], "cancelled request must tell only its cancel, never data nor an error");

    // a request that isn't in loading is cancelled with nothing to be done,
    // never hiding (nor creating) a mask nor telling a cancel
    delegate = [[HMProxyRequestDelegateMock alloc] init];
    request = [[HMProxyRequest alloc] initWithPath:controller path:@"stores.json"];
    request.delegate = delegate;
    [request cancel];
    XCTAssertEqual(delegate.calls.count, 0, "request never loaded must tell no cancel");
    XCTAssertFalse(request.loading, "request never loaded must not be in loading");
    XCTAssertNil(request.mask, "request never loaded must have no mask");
}

- (void)testDidSend {
    // the mask covers the controller while the request is sent, so that its
    // contents can't be touched, transparent until the loading takes long
    UIViewController *controller = [[UIViewController alloc] init];
    HMProxyRequest *request = [[HMProxyRequest alloc] initWithPath:controller path:@"stores.json"];
    [request didSend];
    XCTAssertTrue(request.loading, "request must be in loading");
    XCTAssertEqual(request.mask.superview, controller.view, "mask must cover the controller");
    XCTAssertFalse(request.mask.hidden, "mask must be shown while loading");

    // with no mask the contents of the controller stay usable, as nothing
    // is added over them
    UIViewController *unmasked = [[UIViewController alloc] init];
    request = [[HMProxyRequest alloc] initWithPath:unmasked path:@"stores.json"];
    request.useMask = NO;
    [request didSend];
    XCTAssertTrue(request.loading, "request with no mask must be in loading");
    XCTAssertNil(request.mask, "mask must not be created when not used");
    XCTAssertEqual(unmasked.view.subviews.count, 0, "controller must not be covered when the mask is not used");
}

- (void)testDidReceive {
    UIViewController *controller = [[UIViewController alloc] init];
    HMProxyRequest *request = [[HMProxyRequest alloc] initWithPath:controller path:@"stores.json"];
    [request didSend];
    [request didReceive];
    XCTAssertFalse(request.loading, "request must not be in loading once received");
    XCTAssertEqual(request.mask.alpha, 0.0, "mask must be faded out once received");

    // the mask that is not used is never created, not even to be hidden
    UIViewController *unmasked = [[UIViewController alloc] init];
    request = [[HMProxyRequest alloc] initWithPath:unmasked path:@"stores.json"];
    request.useMask = NO;
    [request didSend];
    [request didReceive];
    XCTAssertFalse(request.loading, "request with no mask must not be in loading once received");
    XCTAssertNil(request.mask, "mask must not be created to be hidden");
    XCTAssertEqual(unmasked.view.subviews.count, 0, "controller must not be covered once received");
}

- (void)testDidReceiveError {
    // the error is shown in an alert over the controller and told to the
    // delegate
    NSError *error = [NSError errorWithDomain:@"test" code:1 userInfo:@{NSLocalizedDescriptionKey : @"the request timed out"}];
    HMViewControllerMock *controller = [[HMViewControllerMock alloc] init];
    HMProxyRequestDelegateMock *delegate = [[HMProxyRequestDelegateMock alloc] init];
    HMProxyRequest *request = [[HMProxyRequest alloc] initWithPath:controller path:@"stores.json"];
    request.delegate = delegate;
    [request didReceiveError:error];
    XCTAssertTrue([controller.presented isKindOfClass:UIAlertController.class], "error must be shown in an alert");
    XCTAssertEqualObjects(delegate.calls, @[@"error"], "error must be told to the delegate");

    // with no alert the error is only told to the delegate, as nothing is
    // shown over the controller
    controller.presented = nil;
    request.useAlert = NO;
    [request didReceiveError:error];
    XCTAssertNil(controller.presented, "alert must not be shown when not used");
    XCTAssertEqualObjects(delegate.calls, (@[@"error", @"error"]), "error with no alert must still be told to the delegate");
}

@end
