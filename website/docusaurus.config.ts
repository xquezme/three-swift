import {themes as prismThemes} from 'prism-react-renderer';
import type {Config} from '@docusaurus/types';
import type * as Preset from '@docusaurus/preset-classic';

const siteUrl = 'https://xquezme.github.io';
const baseUrl = '/three-swift-metal/';

const structuredData = {
  '@context': 'https://schema.org',
  '@graph': [
    {
      '@type': 'WebSite',
      '@id': `${siteUrl}${baseUrl}#website`,
      url: `${siteUrl}${baseUrl}`,
      name: 'ThreeSwift',
      description:
        'A Swift + Metal port of three.js r187 for Apple platforms, with paired Three.js and Three.swift examples.',
      inLanguage: 'en',
    },
    {
      '@type': 'SoftwareSourceCode',
      name: 'ThreeSwift',
      description:
        'A pure-Swift port of three.js r187 for Apple platforms whose only rendering engine is Metal.',
      url: `${siteUrl}${baseUrl}`,
      codeRepository: 'https://github.com/xquezme/three-swift-metal',
      programmingLanguage: 'Swift',
      runtimePlatform: 'macOS, iOS, tvOS, visionOS',
      license: 'https://opensource.org/licenses/MIT',
      author: {'@id': `${siteUrl}${baseUrl}#organization`},
      publisher: {'@id': `${siteUrl}${baseUrl}#organization`},
    },
    {
      '@type': 'Organization',
      '@id': `${siteUrl}${baseUrl}#organization`,
      name: 'ThreeSwift contributors',
      url: 'https://github.com/xquezme/three-swift-metal',
      logo: `${siteUrl}${baseUrl}img/logo.svg`,
    },
  ],
};

const config: Config = {
  title: 'ThreeSwift',
  tagline: 'A Swift + Metal port of three.js r187',
  favicon: 'img/favicon.svg',

  url: siteUrl,
  baseUrl,
  organizationName: 'xquezme',
  projectName: 'three-swift-metal',
  trailingSlash: false,

  onBrokenLinks: 'throw',
  onBrokenAnchors: 'throw',
  onDuplicateRoutes: 'throw',

  i18n: {
    defaultLocale: 'en',
    locales: ['en'],
  },

  headTags: [
    {
      tagName: 'script',
      attributes: {type: 'application/ld+json'},
      innerHTML: JSON.stringify(structuredData),
    },
  ],

  stylesheets: [`${baseUrl}css/paired-tabs.css`],
  scripts: [{src: `${baseUrl}js/paired-tabs.js`, defer: true}],

  presets: [
    [
      'classic',
      {
        docs: {
          sidebarPath: './sidebars.ts',
          editUrl: 'https://github.com/xquezme/three-swift-metal/tree/main/website/',
          routeBasePath: 'docs',
          breadcrumbs: true,
          showLastUpdateTime: false,
          lastVersion: '0.1.0',
          versions: {
            current: {
              label: 'Next',
              path: 'next',
            },
            '0.1.0': {
              label: '0.1.0',
            },
          },
        },
        blog: false,
        theme: {
          customCss: './src/css/custom.css',
        },
        sitemap: {
          changefreq: 'weekly',
          priority: 0.5,
          filename: 'sitemap.xml',
        },
      } satisfies Preset.Options,
    ],
  ],

  themeConfig: {
    image: 'img/logo.svg',
    metadata: [
      {name: 'keywords', content: 'ThreeSwift, three.js, Swift, Metal, 3D graphics, Apple platforms'},
      {name: 'author', content: 'ThreeSwift contributors'},
      {name: 'twitter:card', content: 'summary_large_image'},
    ],
    colorMode: {
      defaultMode: 'light',
      respectPrefersColorScheme: true,
      disableSwitch: false,
    },
    navbar: {
      title: 'ThreeSwift',
      logo: {
        alt: 'ThreeSwift',
        src: 'img/logo.svg',
        srcDark: 'img/logo.svg',
      },
      items: [
        {to: '/docs', label: 'Docs', position: 'left'},
        {
          type: 'dropdown',
          label: 'Guides',
          position: 'left',
          items: [
            {to: '/docs/guides/getting-started', label: 'Getting Started'},
            {to: '/docs/guides/migration-guide', label: 'Migration Guide'},
            {to: '/docs/guides/architecture', label: 'Architecture'},
          ],
        },
        {to: '/docs/modules', label: 'Modules', position: 'left'},
        {to: '/docs/api', label: 'API', position: 'left'},
        {
          type: 'docsVersionDropdown',
          position: 'right',
          dropdownActiveClassDisabled: true,
        },
        {
          href: 'https://github.com/xquezme/three-swift-metal',
          label: 'GitHub',
          position: 'right',
        },
      ],
    },
    footer: {
      style: 'light',
      links: [
        {
          title: 'Docs',
          items: [
            {label: 'Overview', to: '/docs'},
            {label: 'Getting Started', to: '/docs/guides/getting-started'},
            {label: 'Migration Guide', to: '/docs/guides/migration-guide'},
            {label: 'Architecture', to: '/docs/guides/architecture'},
          ],
        },
        {
          title: 'Reference',
          items: [
            {label: 'Modules', to: '/docs/modules'},
            {label: 'API Reference', to: '/docs/api'},
            {label: 'Changelog', href: 'https://github.com/xquezme/three-swift-metal/blob/main/CHANGELOG.md'},
          ],
        },
        {
          title: 'Project',
          items: [
            {label: 'GitHub', href: 'https://github.com/xquezme/three-swift-metal'},
            {label: 'three.js', href: 'https://threejs.org'},
            {label: 'Issues', href: 'https://github.com/xquezme/three-swift-metal/issues'},
          ],
        },
      ],
      copyright: `Copyright © ${new Date().getFullYear()} ThreeSwift contributors. Three.js is MIT licensed.`,
    },
    prism: {
      additionalLanguages: ['swift', 'glsl', 'bash', 'json'],
      theme: prismThemes.github,
      darkTheme: prismThemes.dracula,
    },
    docs: {
      sidebar: {
        hideable: true,
        autoCollapseCategories: true,
      },
    },
  } satisfies Config['themeConfig'],
};

export default config;
