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

const tsSample = `import * as THREE from 'three';

const scene: THREE.Scene = new THREE.Scene();
const camera: THREE.PerspectiveCamera = new THREE.PerspectiveCamera(75, 16 / 9, 0.1, 1000);
const geometry: THREE.BoxGeometry = new THREE.BoxGeometry(1, 1, 1);
const material: THREE.MeshStandardMaterial = new THREE.MeshStandardMaterial({ color: 0x00ff00 });
const mesh: THREE.Mesh = new THREE.Mesh(geometry, material);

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
      'Scene, Mesh, PerspectiveCamera, and BufferGeometry keep Three.js names, defaults, mutability, and behavior.',
  },
  {
    title: 'Metal only',
    description:
      'One renderer target and one backend. Metal renders shaders, shadows, render targets, instancing, and readback. There is no WebGL layer.',
  },
  {
    title: 'Pure Swift, no dependencies',
    description:
      'Products link only Apple system frameworks. They build for iOS, macOS, tvOS, and visionOS. Math uses Float32 simd. Scene objects use the main actor. Value types are Sendable.',
  },
  {
    title: 'Paired examples',
    description:
      'Each guide and API example shows Three.js, optional TypeScript, and Three.swift tabs. The examples are static HTML and work without JavaScript.',
  },
  {
    title: 'Generated API reference',
    description:
      'Each public type, initializer, property, and method comes from source comments. Paired examples stay in the generated pages.',
  },
  {
    title: 'Versioned documentation',
    description:
      'Each release gets a fixed docs snapshot. Next tracks the main branch. GitHub Pages serves static HTML.',
  },
];

export default function Home(): ReactNode {
  const logoUrl = useBaseUrl('/img/logo.svg');
  const heroImageUrl = useBaseUrl('/img/hero.png');

  return (
    <Layout
      title="Swift + Metal port of Three.js"
      description="ThreeSwift is a Swift port of Three.js for Apple platforms. It uses Metal only. Each example pairs Three.js and Three.swift."
    >
      <header className={styles.hero}>
        <div className={styles.heroInner}>
          <img className={styles.heroMark} src={logoUrl} alt="" width={64} height={64} />
          <p className={styles.eyebrow}>Swift + Metal · Three.js</p>
          <h1 className={styles.title}>ThreeSwift</h1>
          <p className={styles.subtitle}>
            A Swift port of Three.js for iOS and macOS. It keeps Three.js class names, uses
            value-type math, and renders with Metal only.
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
            Swift only · no runtime dependencies · iOS and macOS targets · paired examples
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
              <p className={styles.sectionEyebrow}>Examples</p>
              <h2>The same scene in three languages.</h2>
              <p>
                Switch between Three.js, TypeScript, and Three.swift. All blocks are static HTML.
                Examples work without JavaScript.
              </p>
            </div>
            <div className={styles.codeCard}>
              <CodeBlock language="js">{jsSample}</CodeBlock>
              <CodeBlock language="typescript">{tsSample}</CodeBlock>
              <CodeBlock language="swift">{swiftSample}</CodeBlock>
            </div>
          </div>
        </section>

        <section className={styles.featuresSection}>
          <div className={styles.container}>
            <div className={styles.sectionHead}>
              <p className={styles.sectionEyebrow}>Design</p>
              <h2>Three.js API with Swift and Metal.</h2>
              <p>
                ThreeSwift uses the public Three.js API as the specification. It uses Swift value
                types, strict concurrency, and Metal for rendering.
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
              <p className={styles.sectionEyebrow}>Start</p>
              <h2>Read the guides. Then use the API.</h2>
              <p>
                Install with Swift Package Manager. Build a first scene. Use the migration checklist
                for existing code. The API reference lists every public symbol.
              </p>
            </div>
            <div className={styles.ctaActions}>
              <Link className={`${styles.button} ${styles.primary}`} to="/docs/guides/getting-started">
                Getting started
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
