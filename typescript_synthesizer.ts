// typescript_synthesizer.ts
// A TypeScript synthesizer for the continuum primitives.
// Scripts aren't the readout. Scripts are the generators.
// The readout is whatever the continuum resolves to.

export type ContKey = number;
export type Axis = (i: number) => number;

export const unitInterval = (i: number): number => i / 1000;

export const harmonicAxis = (n: number) => (i: number): number =>
  Math.pow(2, i / n);

export const symmetrize = (x: number): number => -x;

export const sineSymmetry = (x: number): number => Math.sin(x);

// The synthesizer: declare axes, get a continuum
export class Synthesizer {
  private axes: Axis[] = [];

  addAxis(a: Axis): this {
    this.axes.push(a);
    return this;
  }

  // Resolve at any index across all axes
  resolve(i: number): number[] {
    return this.axes.map((a) => a(i));
  }

  // Span: all moments across all moments
  span(n: number): number[][] {
    return Array.from({ length: n }, (_, i) => this.resolve(i));
  }
}

// Usage: say what you want, get the continuum
const s = new Synthesizer()
  .addAxis(unitInterval)
  .addAxis(harmonicAxis(12));

console.log(s.span(8));
