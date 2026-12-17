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

#import "HMResourcesTest.h"

@implementation HMResourcesTest

- (void)testLocalizedString {
    // the default value is used when there's no resources bundle (as in the
    // host of the tests) or no text for the key, never a missing string (eg:
    // the title of the button of an alert, that can't be presented without)
    XCTAssertEqualObjects([HMResources localizedString:@"Confirm" withDefault:@"Confirm"], @"Confirm", "text must be the default one");
    XCTAssertEqualObjects([HMResources localizedString:@"ConnectionError" withDefault:@"Connection Error"], @"Connection Error", "text must be the default one");
    XCTAssertEqualObjects(HMDefaultString(@"Unknown", @"Default"), @"Default", "text with no key must be the default one");
}

@end
