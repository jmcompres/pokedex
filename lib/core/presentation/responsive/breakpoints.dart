const double kCompactWidthBreakpoint = 600;
const double kMediumWidthBreakpoint = 840;
const double kExpandedWidthBreakpoint = 1200;
const double kDetailTwoColumnBreakpoint = 760;

int catalogColumnsForWidth(double width) {
  if (width >= kExpandedWidthBreakpoint) return 4;
  if (width >= kMediumWidthBreakpoint) return 3;
  if (width >= kCompactWidthBreakpoint) return 2;
  return 1;
}
