import type {SidebarsConfig} from '@docusaurus/plugin-content-docs';
import apiSidebar from './api-sidebar.json';

const moduleDocs = [
  'ThreeMath',
  'ThreeCore',
  'ThreeTextures',
  'ThreeMaterials',
  'ThreeNodes',
  'ThreeCurves',
  'ThreeGeometries',
  'ThreeObjects',
  'ThreeAnimation',
  'ThreeAudio',
  'ThreeHelpers',
  'ThreeControls',
  'ThreeRenderMetal',
  'ThreePostprocessing',
  'ThreeLoaders',
  'ThreeExporters',
  'ThreeDSL',
];

const sidebars: SidebarsConfig = {
  docsSidebar: [
    {
      type: 'doc',
      id: 'index',
      label: 'Overview',
    },
    {
      type: 'category',
      label: 'Guides',
      link: {
        type: 'generated-index',
        title: 'Guides',
        description:
          'Install ThreeSwift, translate a three.js scene, and learn how the package is put together.',
        slug: '/guides',
      },
      items: [
        {type: 'doc', id: 'guides/getting-started', label: 'Getting Started'},
        {type: 'doc', id: 'guides/migration-guide', label: 'Migration Guide'},
        {type: 'doc', id: 'guides/architecture', label: 'Architecture'},
      ],
    },
    {
      type: 'category',
      label: 'Modules',
      link: {
        type: 'doc',
        id: 'modules/index',
      },
      items: moduleDocs.map((module) => ({
        type: 'doc' as const,
        id: `modules/${module}`,
        label: module,
      })),
    },
    {
      type: 'category',
      label: 'Coverage',
      link: {
        type: 'doc',
        id: 'coverage/index',
      },
      items: [
        {type: 'doc', id: 'coverage/docs-pages', label: 'Docs Pages'},
        {type: 'doc', id: 'coverage/upstream-tests', label: 'Upstream Tests'},
      ],
    },
    {
      type: 'category',
      label: 'API Reference',
      link: {
        type: 'doc',
        id: 'api/index',
      },
      items: apiSidebar as SidebarsConfig[string],
    },
  ],
};

export default sidebars;
