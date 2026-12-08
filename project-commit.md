# Proposed title

Round-by-round soundness of FRI: from interactive proofs to proximity testing

## Abstract

FRI (Fast Reed–Solomon Interactive Oracle Proof of Proximity) is the low-degree test at the core of many modern succinct proof systems, such as STARKs. It lets a verifier check, with few queries, that a function is close to a low-degree polynomial. This is the same problem that low-degree tests solve in the PCP theorem, but FRI solves it in the Interactive Oracle Proof model, which combines interaction with oracle access. The project is theoretical. I will study FRI and its soundness analysis, following the recent simplified proof by Garreta, Mohnblatt and Wagner (A Simplified Round-by-round Soundness Proof of FRI, TCC 2026, ePrint 2025/1993).

## Report

- introduce Reed–Solomon codes, the IOP-of-proximity model, and how it relates to the interactive proofs and PCPs from the course.
- present the FRI protocol and its complexity (rounds, queries, proof length).
- explain round-by-round soundness and why it is the notion needed to make FRI non-interactive with Fiat–Shamir, using the sumcheck protocol as a warm-up example;
- work through the main soundness proof in detail. The coding-theory ingredient it relies on (mutual correlated agreement / proximity gaps) is stated and explained, not proven.
