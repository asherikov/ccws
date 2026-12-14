---
name: hiearch
description: Generate hierarchical decomposition diagrams and views using the hiearch tool. Use when creating architecture diagrams, package dependency visualizations, state machine diagrams, use case diagrams, or any hierarchical structure visualization. Supports Graphviz output in SVG and other formats.
---

# Hiearch

## Overview

Hiearch is a diagram generator that creates hierarchical decomposition visualizations from YAML configuration files. It processes input files to generate structured diagrams showing relationships between entities (nodes and edges) with customizable views and styling.

## When to Use This Skill

This skill should be used when:
- Generating architecture diagrams showing package hierarchies
- Creating state machine visualizations
- Building use case diagrams
- Visualizing hierarchical decomposition of systems
- Creating structured views of complex relationships
- Generating documentation diagrams with consistent styling

## Core Concepts

### Input Files
Hiearch processes YAML files that define:
- **Views**: Different perspectives on the hierarchy for selective node visualization
- **Nodes**: Entities in the hierarchy with IDs, labels, and properties
- **Edges**: Relationships between nodes
- **Styles**: Visual formatting options for nodes and edges (colors, shapes, fonts)

### Views
Views define which nodes are visualized and how they are selected:
- **hh_legend_view**: Legends for node and edge styles
- **hh_state_machine_view**: State machine diagrams
- **hh_use_case_view**: Use case diagrams
- **default**: Default view

Views are primarily intended for selective visualization of nodes. Visualization style is a secondary feature.

### Node Selection

Nodes can be selected using several methods:

#### Tags
Assign tags to nodes and reference them in views:
```yaml
nodes:
    - id: mynode
      tags: [important, core]

views:
    - id: core_view
      tags: [core]
```

#### Autotagging
Nodes and edges are automatically tagged based on their structural relationships:
- Nodes with a scope get `hh:scope:<scope_id>` tags for each scope parent, including ancestors up the scope chain
- Nodes with a style reference get `hh:style:<style_id>` tag, plus tags for all parent styles up the style chain
- Nodes with a style subsection also get tags for the style chain of their scope visualization
- Edges with a style reference get `hh:style:<style_id>` tag, plus tags for all parent styles up the style chain
- Entities that reference a style with `tags: false` inherit visual properties
  but do NOT get `hh:style:*` tags
- Nodes referencing a style with `propagate_tags: false` inherit visual
  properties but receive neither the style's tags nor its generated
  `hh:style:*` tags

Tags propagate through the hierarchy: a node with scope `a` gets `hh:scope:a`, and if `a` itself has scope `g`, the node also gets `hh:scope:g`. The same applies to style chains. Entities without tag inheritance are excluded from style tag propagation.

These auto-generated tags can be used in views for selection:
```yaml
nodes:
    - id: ["A", a]
      # gets hh:scope:g
      scope: g
    - id: ["B", b]
      # gets hh:scope:a and hh:scope:g
      scope: a
    - id: ["C", c]
      # gets hh:style:i and hh:style:h
      style: i
    - id: ["D", d]
      # combined: hh:scope:g + hh:style:i + hh:style:h
      scope: g
      style: i
    - id: ["E", e]
      # multiscoping: hh:scope:a + hh:scope:g
      scope: [a, g]
    - id: ["F", f]
      # inherits style but NO hh:style:* tags
      style:
          node: i
          scope: i
          tags: false
    - id: ["G", g]
    - id: ["H", h]
      graphviz:
          shape: box
    - id: ["I", i]
      style: h
      graphviz:
          style: filled
          fillcolor: lightblue

edges:
    - link: [a, b]
    - link: [a, c, j]
      graphviz:
          color: red
    - link: [b, c]
      style: j

views:
    - id: scope_parent
      # A, B, D, E
      tags: ["hh:scope:g"]
    - id: scope_child
      # B and E
      tags: ["hh:scope:a"]
    - id: style_base
      # C, D, I (all inherit hh:style:h; F excluded by tags: false)
      tags: ["hh:style:h"]
    - id: style_derived
      # C and D
      tags: ["hh:style:i"]
    - id: style_no_tags
      # same as style_base -- F excluded from hh:style:* tags
      tags: ["hh:style:h"]
    - id: combined
      # A, B, C, D, E, I (union of hh:scope:g and hh:style:h), with styled edges
      tags: ["hh:scope:g", "hh:style:h"]
      edge_tags: ["hh:style:j"]
      neighbours: direct
```

### Edge Selection

#### Tags
Edges can be tagged similarly to nodes. Views use `edge_tags` to select only
edges with matching tags. Edges are filtered before neighbour selection, so
neighbour discovery only follows tagged edges.
```yaml
edges:
    - link: [a, b]
      tags: [control]
    - link: [a, c]
      tags: [data]

views:
    - id: control_view
      edge_tags: [control]
      neighbours: direct
```

When `edge_tags` is not specified, edges with the `default` tag are included
(matching node `tags` behavior). Multiple tags use OR/union semantics.

#### Explicit Node IDs
List specific node IDs in the view:
```yaml
views:
    - id: specific
      nodes: [node1, node2, node3]
```

#### Neighbour Selection
Control which connected nodes are included:
- `explicit`: Only explicitly listed nodes
- `direct`: Nodes directly connected to selected nodes
- `direct_with_parents`: Directly connected nodes and their parent scopes
- `parent`: Parent nodes up the hierarchy
- `all_parents`: Explicitly selected nodes and all their ancestor scopes
- `recursive_in`: Recursively select nodes connected inward
- `recursive_out`: Recursively select nodes connected outward
- `recursive_all`: Both recursive_in and recursive_out

#### View Expansion
Automatically generate expanded views for specific nodes:
```yaml
views:
    - id: packages
      nodes: [root_node]
      expand: [recursive_all]
```

This generates separate diagrams for each node showing its subtree.

### Output Formats
- **SVG**: Scalable Vector Graphics (default)
- **svg:cairo**: SVG with embedded images (recommended when nodes include external image files)
- Other Graphviz-supported formats (PNG, PDF, etc.)

## Usage

### Basic Command

```bash
hiearch <input-file.yaml> [options]
```

### Options

- `-o OUTPUT`, `--output OUTPUT`: Output directory (default: current directory)
- `-f FORMAT`, `--format FORMAT`: Output format (default: svg)
- `-t TEMP_DIR`, `--temp-dir TEMP_DIR`: Temporary files output directory (defaults to output directory)
- `-r DIR`, `--resource-dirs DIR`: Directories to search for graphical resources (can be specified multiple times)
- `-h`, `--help`: Show help message

### Examples

Generate diagram from a YAML configuration:
```bash
hiearch config.yaml -o ./diagrams
```

Generate self-contained SVG with embedded images:
```bash
hiearch config.yaml -o ./diagrams -f svg:cairo
```

Generate in PNG format:
```bash
hiearch config.yaml -o ./output -f png
```

Process multiple input files:
```bash
hiearch file1.yaml file2.yaml -o ./diagrams
```

## Input File Structure

### Basic View Definition

```yaml
views:
    - id: my_view
      nodes: [root_node]
      neighbours: recursive_all
      expand: [recursive_all]
```

### Node and Edge Definitions

```yaml
nodes:
    - id: root
      label: Root Node
      tags: [core]
    - id: child1
      label: Child One
      scope: root

edges:
    - link: [root, child1]
      label: connects to
```

Edges use `link: [source, target]`; an optional third item names an edge style.

### Node and Edge Styles

Prefer setting style of nodes and edges using node and edge styles instead of styling options provided in the views:

```yaml
nodes:
    - id: mynode
      label: My Node
      graphviz:
          shape: box
          style: "rounded,filled"
          fillcolor: lightblue

edges:
    - link: [node1, node2]
      graphviz:
          color: blue
          style: bold
```

#### Style Subsections

The `style` parameter of nodes and edges accepts an optional subsection
instead of a plain style reference. The subsection selects whether tags of the
referenced styles are inherited.

Nodes are visualized either as nodes or as scopes (expanded subgraphs),
depending on whether they have children in a view, so their subsection selects
a style per visualization mode:

```yaml
nodes:
    - id: ["A", a]
      style:
          node: style_node      # used when A is visualized as a node
          scope: style_scope    # used when A is visualized as a scope
          tags: true            # inherit tags of the referenced styles
      scope: g
```

Edges have a single visualization, so their subsection has a single `edge`
key:

```yaml
edges:
    - link: [a, b, style_edge]
      tags: [control]
      graphviz:
          color: red
    - link: [b, c]
      style:
          edge: style_edge      # used for the edge
          tags: false           # do not inherit tags of the referenced style
```

The `b → c` edge inherits `color: red` from `style_edge` but does not inherit
the `control` tag. Disabling tag inheritance is useful for referencing style
definitions that have specialized tags without pulling those tags into the
referencing entity. Such an entity is not automatically tagged with the styles
it references either.

- A plain `style: id` reference applies to both node and scope visualizations.
- `tags` defaults to `true`; `tags: false` disables inherited and automatic
  style tags.
- `propagate_tags: false` on a style node prevents its tags from propagating
  to referencing nodes; it is not inherited by intermediate styles.
- Each subsection key styles its own visualization. A node subsection selects
  `node` and `scope` independently; an omitted `scope` key reuses the `node`
  style, and an omitted `node` key leaves the node visualization with its own
  attributes only.
- Attributes and substitutions of the node itself are applied on top of the
  attributes of both styles. Substitutions and the `{style}` label field are
  resolved separately for each visualization mode.
- Nodes are automatically tagged with the style ancestors of both
  visualizations, so views can select them by the style of either
  visualization.

Views support graph settings only, declared directly in the `graphviz`
section. A view style is a view with an explicitly empty node list, it is
never rendered itself. Views reference a view style with the `style`
parameter, either with a subsection with the `view` key or with a plain style
reference, both merge the graph settings of the referenced style, the
attributes of the view take precedence over the referenced ones. Views have
no automatic tagging, their subsection has no `tags` key.

The style subsection of a view references a style per graphviz group of the
view: the `node` and `scope` keys reference the node and the scope
visualization of a node style, the `edge` key references an edge style and the
`view` key references a view style. Node and edge defaults of a view are
declared with node and edge styles. An omitted `scope` key reuses the style
referenced by `node`, so the node style applies to the scope group of the view
as well; an omitted `node` key contributes nothing to the node group.

```yaml
views:
    - id: style
      nodes: []                # explicitly empty view is not rendered
      graphviz:
          style: filled
          bgcolor: coral
    - id: subsection
      nodes: [test1, test2]
      style:
          node: node_style     # node defaults
          scope: node_style    # scope (cluster) defaults
          edge: edge_style     # edge defaults
          view: style          # graph attributes
      graphviz:
          bgcolor: lightblue   # takes precedence over the referenced style
    - id: plain
      nodes: [test1, test2]
      style: style             # a plain reference merges the graph settings
```

#### Label Formatting

Use the `graphviz.hh_label_format` attribute to format node and scope labels.
It supports HTML-like labels and Python format fields. The `{label}`, `{id}`,
`{scope}` and `{style}` fields are always available; `{style}` resolves to the
style of the current visualization. Additional fields come from the node's
`substitutions`.

```yaml
nodes:
    - id: ["A", a]
      substitutions: {suffix: "!"}
      graphviz:
          hh_label_format: '<<B>{label}{suffix}</B> ({id})>'
```

A label format can be declared by a node or inherited from a style. View node
and scope defaults, including their label formats, are selected through
`style.node` and `style.scope`.

Edges also support `graphviz.hh_label_format`. A string formats the center
label; a three-item list formats the tail, center and head labels. Fields are
`{label}`, `{id}`, `{node_in}`, `{node_out}` and `{style}`, plus edge
`substitutions`.

#### Automatic Colors

Use `auto` as a Graphviz color value to generate a deterministic color from the
node or edge identity, style and label. Supported attributes include `color`,
`fillcolor`, `fontcolor`, `edgecolor` and `linecolor`.

```yaml
nodes:
    - id: ["A", a]
      graphviz:
          fillcolor: auto
edges:
    - link: [a, a]
      graphviz:
          color: auto
```

## Installation

Hiearch should be installed with pipx:

```bash
pipx install hiearch
```

Verify installation:
```bash
hiearch --help
```

## Best Practices

1. **Define Clear Views**: Each view should have a distinct purpose and not be empty
2. **Use Node and Edge Styles**: Prefer setting style of nodes and edges using node and edge styles instead of styling options provided in the views
3. **Organize Input Files**: Keep YAML configuration files in a dedicated directory (e.g., `diagrams/` or `docs/diagrams/`)
4. **Use Meaningful IDs**: Node and view IDs should be descriptive and follow naming conventions
5. **Leverage Node Selection Features**: Use tags, explicit IDs, neighbour selection, and expansion options to control which nodes appear in each view
6. **Output Organization**: Use the `-o` flag to organize generated diagrams in a dedicated directory
7. **Use svg:cairo for Embedded Images**: When node styles include other image files, use svg:cairo format to embed them in the output

## Common Patterns

### State Machine Diagram

State machine views are built-in and can be referenced in input files to generate state transition diagrams.

### Use Case Diagram

Use case views are built-in and can be referenced to generate use case relationship diagrams.

## Troubleshooting

### "All views are empty" Error
This occurs when no nodes match the view definitions. Ensure your input files define entities that match the view criteria.

### Missing Output Files
Check that the output directory exists and is writable. Use `-t` to specify a separate temp directory if needed.

### Format Issues
Verify the output format is supported by Graphviz. SVG is the most reliable and recommended format. Use svg:cairo when nodes include external image files.
