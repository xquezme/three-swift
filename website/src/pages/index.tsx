import type {ReactNode} from 'react';
import Layout from '@theme/Layout';
import Link from '@docusaurus/Link';
import CodeBlock from '@theme/CodeBlock';
import useBaseUrl from '@docusaurus/useBaseUrl';
import styles from './index.module.css';

const jsSample = `import * as THREE from 'three';

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(75, 16 / 9, 0.1, 1000);
const geometry = new THREE.BoxGeometry(1, 1, 1);
const material = new THREE.MeshStandardMaterial({ color: 0x00ff00 });
const mesh = new THREE.Mesh(geometry, material);

scene.add(mesh);
camera.position.z = 5;`;

const swiftSample = `import ThreeSwift

@MainActor
func quickStart(canvas: MetalCanvas) throws {
    let scene = Scene()
    let camera = PerspectiveCamera(75, 16.0 / 9.0, 0.1, 1000)
    let geometry = BoxGeometry(1, 1, 1)
    let material = MeshStandardMaterial(parameters: .init(color: 0x00ff00))
    let mesh = Mesh(geometry: geometry, material: material)

    scene.add(mesh)
    camera.position.z = 5

    let renderer = MetalRenderer(canvas: canvas)
    renderer.render(scene, camera)
}`;

const features = [
  {
    title: 'Class-for-class API',
    description:
      'Scene, Mesh, PerspectiveCamera, BufferGeometry: three.js r187 names, defaults, property mutability, and behavior translate line by line.',
  },
  {
    title: 'Metal only',
    description:
      'One renderer target and one backend. Metal handles shaders, shadows, render targets, instancing, and readback without a WebGL layer.',
  },
  {
    title: 'Pure Swift, no dependencies',
    description:
      'Products link only Apple system frameworks and run across iOS, macOS, tvOS, and visionOS, with iOS and macOS as first-class targets. Math is Float32 simd, scene objects are main-actor isolated, and value types are Sendable.',
  },
  {
    title: 'Paired examples',
    description:
      'Every guide and API example places the three.js original beside its Three.swift translation, switchable in place and readable without JavaScript.',
  },
  {
    title: 'Generated API reference',
    description:
      'Every public type, initializer, property, and method is documented from source comments, with paired examples preserved.',
  },
  {
    title: 'Versioned documentation',
    description:
      'Each release gets a pinned docs snapshot while Next tracks the branch. The whole site is static HTML on GitHub Pages.',
  },
];

export default function Home(): ReactNode {
  const logoUrl = useBaseUrl('/img/logo.svg');
  const heroImageUrl = useBaseUrl('/img/hero.png');

  return (
    <Layout
      title="Swift + Metal port of three.js"
      description="ThreeSwift is a pure-Swift port of three.js r187 for Apple platforms, with first-class iOS and macOS support, rendered only with Metal, with paired Three.js and Three.swift examples."
    >
      <header className={styles.hero}>
        <div className={styles.heroInner}>
          <img className={styles.heroMark} src={logoUrl} alt="" width={64} height={64} />
          <p className={styles.eyebrow}>Swift + Metal · three.js r187</p>
          <h1 className={styles.title}>ThreeSwift</h1>
          <p className={styles.subtitle}>
            The Swift + Metal port of three.js for iOS and macOS. Familiar class names, value-type
            math, and a single renderer backend — Metal.
          </p>
          <div className={styles.actions}>
            <Link className={`${styles.button} ${styles.primary}`} to="/docs/guides/getting-started">
              Get started
            </Link>
            <Link className={`${styles.button} ${styles.secondary}`} to="/docs/guides/migration-guide">
              Migration guide
            </Link>
            <Link className={`${styles.button} ${styles.ghost}`} to="/docs/api">
              API reference
            </Link>
          </div>
          <p className={styles.note}>
            Pure Swift · zero runtime dependencies · iOS + macOS first-class · Apple platforms ·
            paired examples
          </p>
        </div>
        <div className={styles.heroShowcase}>
          <img
            src={heroImageUrl}
            alt="ThreeSwift showcase rendered with Metal: an iridescent teal torus knot, coral sphere, gold icosahedron, and pearl on a pedestal"
            width={1600}
            height={1000}
          />
        </div>
      </header>

      <main>
        <section className={styles.codeSection}>
          <div className={styles.container}>
            <div className={styles.sectionHead}>
              <p className={styles.sectionEyebrow}>Translation surface</p>
              <h2>The same scene in two languages.</h2>
              <p>
                Jump between the three.js original and the Three.swift translation. Both blocks are
                static HTML, so examples stay readable everywhere.
              </p>
            </div>
            <div className={styles.codeCard}>
              <CodeBlock language="js">{jsSample}</CodeBlock>
              <CodeBlock language="swift">{swiftSample}</CodeBlock>
            </div>
          </div>
        </section>

        <section className={styles.featuresSection}>
          <div className={styles.container}>
            <div className={styles.sectionHead}>
              <p className={styles.sectionEyebrow}>Built for translation</p>
              <h2>Three.js semantics, Apple-native foundation.</h2>
              <p>
                ThreeSwift keeps the public three.js r187 API as the specification while using
                Swift value types, strict concurrency, and Metal for everything that draws.
              </p>
            </div>
            <div className={styles.featureGrid}>
              {features.map((feature) => (
                <article className={styles.featureCard} key={feature.title}>
                  <h3>{feature.title}</h3>
                  <p>{feature.description}</p>
                </article>
              ))}
            </div>
          </div>
        </section>

        <section className={styles.ctaSection}>
          <div className={styles.ctaCard}>
            <div>
              <p className={styles.sectionEyebrow}>Start porting</p>
              <h2>Read the guides, then follow the API.</h2>
              <p>
                Install through Swift Package Manager, build a first scene, and walk the migration
                checklist. Every public symbol is linked from the API reference.
              </p>
            </div>
            <div className={styles.ctaActions}>
              <Link className={`${styles.button} ${styles.primary}`} to="/docs/guides/getting-started">
                Getting Started
              </Link>
              <Link className={`${styles.button} ${styles.secondary}`} to="/docs/modules">
                Browse modules
              </Link>
            </div>
          </div>
        </section>
      </main>
    </Layout>
  );
}
