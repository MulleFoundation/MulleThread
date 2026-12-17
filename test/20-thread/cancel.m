#import <MulleThread/MulleThread.h>


@interface Foo : NSObject
@end


@implementation Foo

- (int) runServer:(id) argument
{
   return( MulleThreadGoIdle);
}

@end



int   main( int argc, const char * argv[])
{
   MulleThread       *thread;
   Foo               *foo;

#ifdef __MULLE_OBJC__
   if( mulle_objc_global_check_universe( __MULLE_OBJC_UNIVERSENAME__) != mulle_objc_universe_is_ok)
      return( 1);
#endif

   foo    = [Foo instance];
   thread = [MulleThread mulleThreadWithTarget:foo
                                      selector:@selector( runServer:)
                                        object:nil];
   //
   // Use -mulleStart, not -start: MulleThread needs the joinable variant, so
   // -mulleJoin can wait for the thread to finish. With -start the thread is
   // detached, main may exit before the thread has torn down its stack and
   // TLS, and valgrind then reports the thread's TLS block as "possibly lost".
   //
   [thread mulleStart];
   [thread cancel];
   [thread nudge];  // need to nudge, so thread will notice the cancel
   [thread mulleJoin];

   return( 0);
}
