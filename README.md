# Retail Digital Signage Services

A digital signage management contract for retail environments. This project implements a complete workflow for managing display networks across multiple retail locations, from content creation through hardware deployment to performance monitoring.

## What It Does

Locations register with screen counts that automatically update a global display counter. Content creators upload media to a shared library with type classification and duration tracking. Technicians log hardware installations with model details and serial numbers for warranty tracking. Schedules link content playlists to locations with time windows and repeat patterns. Analytics capture operational metrics including play counts, uptime percentages, and viewer engagement scores.

## Technical Highlights

The register-location function maintains running totals of deployed screens across the network. Content library items track their creators, allowing toggle-content-status to implement creator-only edit controls. Hardware installations timestamp using stacks-block-height and record the installing technician for accountability. Schedules support up to 10 content items per playlist using Clarity list types. The toggle-content-status function demonstrates authorization patterns where creators control their own content independent of platform ownership.
