function ok = fss_runAllTests()
%FSS_RUNALLTESTS  Run fss_selftest, fss_testExtended and the static call trace; returns true when everything passes.
fprintf('--- fss_selftest ---\n'); a = fss_selftest();
fprintf('\n--- fss_testExtended ---\n'); b = fss_testExtended();
fprintf('\n--- fss_traceCalls ---\n'); T = fss_traceCalls(false);
ok = a && b && T.ok; if ok, fprintf('\nALL TESTS PASSED\n'); else, fprintf('\nSOME TESTS FAILED\n'); end
end
