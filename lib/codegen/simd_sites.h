/* A loop's site, and what became of the loop, for the report of
   `ZANE_SIMD_REPORT=1` (docs/experiments/simd-map, step 9). Codegen writes
   the site (Cgt.Sites) into the loop's `llvm.loop` node as
   `!{!"zane.at", !"<site>"}`; a loop of a build without the report has none. */
#ifndef ZANE_SIMD_SITES_H
#define ZANE_SIMD_SITES_H

#include "llvm/Analysis/LoopInfo.h"

#include <initializer_list>
#include <string>

/* The site of the loop with the `llvm.loop` node [id], "" when it has none.
   Where LLVM wrote out a function of `core` for a call, the site is the
   call's. */
std::string zane_site(llvm::MDNode *id);

/* Replaces [l]'s `llvm.loop` node by one that holds [options] and what the
   report reads from it, or by none when both are missing. */
void zane_set_loop(llvm::Loop *l, std::initializer_list<llvm::Metadata *> options);

/* Records a verdict on the loop written at [site]: "simd", "inside" with the
   site of the loop around it, "part" or "scalar" with its reason. */
void zane_verdict(const std::string &site, const char *kind, const std::string &detail);

#endif
