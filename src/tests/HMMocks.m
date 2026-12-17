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

#import "HMMocks.h"

@implementation HMDataPerson

@end

@implementation HMDataDevice

@end

@implementation HMViewControllerMock

- (void)presentViewController:(UIViewController *)viewController animated:(BOOL)animated completion:(void (^)(void))completion {
    self.presented = viewController;
}

@end

@implementation HMProxyRequestDelegateMock

- (id)init {
    self = [super init];
    if(self) { self.calls = [[NSMutableArray alloc] init]; }
    return self;
}

- (void)didReceiveData:(id)data {
    [self.calls addObject:@"data"];
    [self.expectation fulfill];
}

- (void)didReceiveError:(NSError *)error {
    [self.calls addObject:@"error"];
    [self.expectation fulfill];
}

- (void)didCancel {
    [self.calls addObject:@"cancel"];
}

@end
