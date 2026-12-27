; The loop of `stars:map(...)` in programs/map, as it reaches LLVM's loop
; vectorizer (ZANE_DUMP_OPT's `.before` file), in a function of its own, with
; both counters shifted to start at 0 and
; the hints that ask LLVM to vectorize the outer loop.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define void @map(ptr noalias readonly %stars, ptr noalias %out) {
entry:
  br label %v997

v997:                                              
  %.03158.i = phi i64 [ 0, %entry ], [ %v1030, %"map$main()$lambda1.exit.i" ]
  %.03158.i.one = add nuw nsw i64 %.03158.i, 1
  %v998 = shl nuw nsw i64 %.03158.i.one, 5
  %v999 = getelementptr i8, ptr %stars, i64 %v998
  %.unpack.unpack.i.i46.i = load double, ptr %v999, align 1
  %.unpack.elt75.i.i.i = getelementptr inbounds nuw i8, ptr %v999, i64 8
  %.unpack.unpack76.i.i.i = load double, ptr %.unpack.elt75.i.i.i, align 1
  %v1000 = fsub double 0.000000e+00, %.unpack.unpack.i.i46.i
  %v1001 = fsub double 0.000000e+00, %.unpack.unpack76.i.i.i
  %v1002 = fmul double %v1000, %v1000
  %v1003 = fmul double %v1001, %v1001
  %v1004 = fadd double %v1002, %v1003
  %v1005 = fadd double %v1004, 9.000000e-04
  %v1006 = call double @llvm.sqrt.f64(double %v1005)
  %v1007 = fmul double %v1005, %v1006
  %v1008 = fdiv double 1.000000e+00, %v1007
  %v1009 = fmul double %v1000, %v1008
  %v1010 = fmul double %v1001, %v1008
  br label %v1011

v1011:                                             
  %.07296.i.i.i = phi i64 [ 0, %v997 ], [ %v1027, %v1011 ]
  %.sroa.031.095.i.i.i = phi double [ %v1009, %v997 ], [ %v1025, %v1011 ]
  %.sroa.5.094.i.i.i = phi double [ %v1010, %v997 ], [ %v1026, %v1011 ]
  %.07296.i.i.i.one = add nuw nsw i64 %.07296.i.i.i, 1
  %v1012 = shl nuw nsw i64 %.07296.i.i.i.one, 5
  %v1013 = getelementptr i8, ptr %stars, i64 %v1012
  %.unpack.unpack83.i.i.i = load double, ptr %v1013, align 1
  %.unpack.elt84.i.i.i = getelementptr inbounds nuw i8, ptr %v1013, i64 8
  %.unpack.unpack85.i.i.i = load double, ptr %.unpack.elt84.i.i.i, align 1
  %v1014 = fsub double %.unpack.unpack83.i.i.i, %.unpack.unpack.i.i46.i
  %v1015 = fsub double %.unpack.unpack85.i.i.i, %.unpack.unpack76.i.i.i
  %v1016 = fmul double %v1014, %v1014
  %v1017 = fmul double %v1015, %v1015
  %v1018 = fadd double %v1016, %v1017
  %v1019 = fadd double %v1018, 9.000000e-04
  %v1020 = call double @llvm.sqrt.f64(double %v1019)
  %v1021 = fmul double %v1019, %v1020
  %v1022 = fdiv double 5.000000e-05, %v1021
  %v1023 = fmul double %v1014, %v1022
  %v1024 = fmul double %v1015, %v1022
  %v1025 = fadd double %.sroa.031.095.i.i.i, %v1023
  %v1026 = fadd double %.sroa.5.094.i.i.i, %v1024
  %v1027 = add nuw nsw i64 %.07296.i.i.i, 1
  %exitcond.not.i.i47.i = icmp eq i64 %v1027, 2000
  br i1 %exitcond.not.i.i47.i, label %"map$main()$lambda1.exit.i", label %v1011

"map$main()$lambda1.exit.i":                      
  %v1028 = shl nuw nsw i64 %.03158.i.one, 4
  %v1029 = getelementptr i8, ptr %out, i64 %v1028
  store double %v1025, ptr %v1029, align 8
  %.fca.1.gep.i = getelementptr inbounds nuw i8, ptr %v1029, i64 8
  store double %v1026, ptr %.fca.1.gep.i, align 8
  %v1030 = add nuw nsw i64 %.03158.i, 1
  %exitcond.not.i = icmp eq i64 %v1030, 2000
  br i1 %exitcond.not.i, label %exit, label %v997, !llvm.loop !0

exit:
  ret void
}

declare double @llvm.sqrt.f64(double)

!0 = distinct !{!0, !1, !2}
!1 = !{!"llvm.loop.vectorize.enable", i1 true}
!2 = !{!"llvm.loop.vectorize.width", i32 2}
