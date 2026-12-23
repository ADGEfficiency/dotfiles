---
name: chart-create
description: Default colours and chart style. Read this skill whenever creating charts, including stakeholder-facing charts for memos, slides or Confluence pages.
---

## Colours

| Name | Hex | Theme slot | Use |
| --- | --- | --- | --- |
| dark | `#1B1B1B` | dk1 | Body text |
| navy | `#002058` | accent1 | Titles, totals, darkest series |
| blue | `#0854FB` | accent2 | Main series |
| sky | `#72DCFF` | accent3 | Light series |
| teal | `#00BE9B` | accent4 | Contrast series |
| mint | `#02F9BF` | accent5 | Extra accent |
| pale_mint | `#90FFE5` | accent6 | Lightest fill |
| coral | `#FF5869` | hyperlink | Highlight or warning only |
| axis | `#8D8D8D` | dk1 at 50% | Axis lines |
| label | `#6B6B6B` | dk1 at 65% | Tick labels, subtitles |
| grid | `#DDDDDD` | dk1 at 15% | Gridlines |

Series order when nothing else decides it: navy, blue, sky, teal, mint, pale_mint.

## Chart style

### Base style

- No tick marks.
- Light grey horizontal gridlines only, drawn behind the data.
- No top, right or left spine. Keep the bottom axis line, in grey.
- Grey tick labels. Legends have no frame.
- Title: bold navy, 13 pt, left-aligned. State the finding, not the chart type (eg "Actual trading reaches 17% of perfect").
- Subtitle: grey (`label`), 10 pt, under the title. Say what data is shown: metric and units, sample size, date range, source.
- Font: DejaVu Sans.

### Data labels

- Bar charts: label each bar with its value when there is room.
  - Room means the bar is thick or tall enough for a readable label that doesn't overlap.
  - Skip or thin labels when bars are narrow or crowded.
- Line charts: label the final value at the end of each line.
  - Matters most for cumulative series (eg cumulative cashflow), to show where we end up.
- Labels on fills: white on dark fills (navy, blue), dark text on light fills (sky, mint, pale_mint).

### Number formatting

- Thousands separators (`12,345`).
- Consistent decimals per unit: 0 for MW and MWh, 1 for %.
- Large dollar values abbreviated: `$1.2m`, `$350k`.
- Negatives with a minus sign (`-$1.2m`), not brackets.

### Axes

- Axis titles as `Title [Unit]`, eg `Price [$/MWh]`, `Discharge [MW]`, `Cumulative PnL [$]`.
- Tick labels formatted with units where it helps ($, %, MW).
- Never rotate category labels. If they don't fit horizontally, use a horizontal bar chart.
- Time axes:
  - Times in NZT.
  - Short date ticks such as `Mar` or `1 Mar`.
  - No rotated tick labels. Use fewer ticks instead.

### Layout

- More than 6 lines on one chart: split into small multiples instead.
- Small multiples share the y-axis when the point is comparing levels.

### Colour and emphasis

Use these where they help the chart make its point, not by default.

- Highlight one thing: grey out context series and colour only the focus series (navy, or coral for a problem).
- Positive vs negative: blue for gains, coral for losses in waterfalls and PnL bars.
- Zero line: a darker reference line at y=0 when the data crosses zero.
- Same series, same colour across all charts in one memo or deck.

## Matplotlib

```python
import matplotlib.pyplot as plt

PALETTE = {
    "dark": "#1B1B1B",
    "navy": "#002058",
    "blue": "#0854FB",
    "sky": "#72DCFF",
    "teal": "#00BE9B",
    "mint": "#02F9BF",
    "pale_mint": "#90FFE5",
    "coral": "#FF5869",
    "axis": "#8D8D8D",
    "label": "#6B6B6B",
    "grid": "#DDDDDD",
}

plt.rcParams.update({
    "font.family": "sans-serif",
    "font.sans-serif": ["DejaVu Sans"],
    "text.color": PALETTE["dark"],
    "axes.labelcolor": PALETTE["dark"],
    "axes.titlecolor": PALETTE["navy"],
    "axes.titlesize": 13,
    "axes.titleweight": "bold",
    "axes.titlelocation": "left",
    "axes.edgecolor": PALETTE["axis"],
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.spines.left": False,
    "axes.grid": True,
    "axes.grid.axis": "y",
    "axes.axisbelow": True,
    "axes.prop_cycle": plt.cycler(color=[PALETTE[k] for k in ["navy", "blue", "sky", "teal", "mint", "pale_mint"]]),
    "grid.color": PALETTE["grid"],
    "grid.linewidth": 0.75,
    "xtick.color": PALETTE["label"],
    "ytick.color": PALETTE["label"],
    "xtick.major.size": 0,
    "ytick.major.size": 0,
    "legend.frameon": False,
})
```

Title plus subtitle: put the title as axes text above the plot and the subtitle in `set_title`, so both stay left-aligned.

```python
ax.text(0, 1.12, "Finding as a sentence", transform=ax.transAxes, fontsize=13, fontweight="bold", color=PALETTE["navy"], va="bottom")
ax.set_title("Metric, units, n, date range, source", fontsize=10, fontweight="normal", color=PALETTE["label"], pad=8)
```

Data labels on bars and at the end of a line:

```python
bars = ax.bar(categories, values)
ax.bar_label(bars, fmt="{:,.0f}", padding=3, fontsize=9, color=PALETTE["dark"])

(line,) = ax.plot(x, y)
ax.annotate(f"{y[-1]:,.0f}", xy=(x[-1], y[-1]), xytext=(4, 0), textcoords="offset points",
            va="center", fontsize=9, fontweight="bold", color=line.get_color())
```

Dollar formatting for labels and ticks:

```python
from matplotlib.ticker import FuncFormatter

def format_dollars(value, _pos=None):
    sign = "-" if value < 0 else ""
    value = abs(value)
    if value >= 1e6:
        return f"{sign}${value / 1e6:.1f}m"
    if value >= 1e3:
        return f"{sign}${value / 1e3:.0f}k"
    return f"{sign}${value:,.0f}"

ax.yaxis.set_major_formatter(FuncFormatter(format_dollars))
ax.axhline(0, color=PALETTE["axis"], linewidth=1)  # zero line, when data crosses zero
```

For Plotly or other libraries, use the same hex values and rules.
